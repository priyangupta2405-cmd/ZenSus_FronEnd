import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../config/google_auth_config.dart';
import 'google_auth_exception.dart';

bool googleAuthUseDesktopFlow() {
  return Platform.isWindows || Platform.isLinux;
}

/// Desktop loopback OAuth (PKCE). Optional secret only for desktop token exchange
/// when Google Console requires it — never use on web.
const String _desktopClientSecret = String.fromEnvironment('GOOGLE_CLIENT_SECRET');

const int _redirectPort = 8189;

Future<String?> googleAuthDesktopIdToken() async {
  final verifier = _randomToken(32);
  final state = _randomToken(16);
  final HttpServer server;
  try {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, _redirectPort);
  } on SocketException {
    throw GoogleAuthException(
      'Unable to start Google sign-in. Close anything using port $_redirectPort and try again.',
    );
  }
  try {
    final redirectUri = 'http://127.0.0.1:$_redirectPort';
    final authUri = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
      'client_id': GoogleAuthConfig.clientId,
      'redirect_uri': redirectUri,
      'response_type': 'code',
      'scope': 'openid email profile',
      'code_challenge': _codeChallenge(verifier),
      'code_challenge_method': 'S256',
      'state': state,
      'prompt': 'select_account',
    });
    final opened = await launchUrl(
      authUri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened) {
      throw GoogleAuthException(
        'Unable to open the browser for Google sign-in.',
      );
    }

    final pending = _waitForCallback(server);
    unawaited(pending.then((_) {}, onError: (_) {}));
    final request = await pending.timeout(const Duration(minutes: 2));
    final params = request.uri.queryParameters;
    final canceled = params['error'] == 'access_denied';
    request.response
      ..statusCode = HttpStatus.ok
      ..headers.contentType = ContentType.html
      ..write(_callbackPage(success: !canceled && params['code'] != null));
    await request.response.close();

    if (canceled) {
      return null;
    }
    if (params['state'] != state) {
      throw GoogleAuthException('Google sign-in response was rejected');
    }
    final code = params['code'];
    if (code == null || code.isEmpty) {
      final description = params['error_description'];
      throw GoogleAuthException(
        description == null || description.isEmpty
            ? 'Google sign-in failed'
            : description,
      );
    }
    return await _exchangeCode(
      code: code,
      redirectUri: redirectUri,
      verifier: verifier,
    );
  } on TimeoutException {
    throw GoogleAuthException('Google sign-in timed out. Try again.');
  } finally {
    await server.close(force: true);
  }
}

Future<HttpRequest> _waitForCallback(HttpServer server) async {
  await for (final request in server) {
    if (request.uri.path == '/favicon.ico') {
      request.response.statusCode = HttpStatus.noContent;
      await request.response.close();
      continue;
    }
    return request;
  }
  throw GoogleAuthException('Google sign-in was cancelled');
}

Future<String> _exchangeCode({
  required String code,
  required String redirectUri,
  required String verifier,
}) async {
  final fields = <String, String>{
    'code': code,
    'client_id': GoogleAuthConfig.clientId,
    'redirect_uri': redirectUri,
    'grant_type': 'authorization_code',
    'code_verifier': verifier,
  };
  if (_desktopClientSecret.isNotEmpty) {
    fields['client_secret'] = _desktopClientSecret;
  }
  final response = await http
      .post(Uri.parse('https://oauth2.googleapis.com/token'), body: fields)
      .timeout(const Duration(seconds: 15));
  final decoded = jsonDecode(response.body);
  if (decoded is! Map<String, dynamic>) {
    throw GoogleAuthException('Google did not return a token');
  }
  final idToken = decoded['id_token']?.toString();
  if (response.statusCode != 200 || idToken == null || idToken.isEmpty) {
    final description = decoded['error_description']?.toString();
    throw GoogleAuthException(
      description == null || description.isEmpty
          ? 'Google sign-in failed'
          : description,
    );
  }
  return idToken;
}

String _callbackPage({required bool success}) {
  final title = success ? 'Signed in' : 'Sign-in closed';
  final message = success
      ? 'You can close this window and return to ZenSus.'
      : 'Google sign-in was cancelled. You can close this window.';
  return '''
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"><title>ZenSus</title></head>
<body style="font-family: sans-serif; text-align: center; padding-top: 48px;">
  <h1>$title</h1>
  <p>$message</p>
</body>
</html>
''';
}

String _randomToken(int bytes) {
  final random = Random.secure();
  final buffer = List<int>.generate(bytes, (_) => random.nextInt(256));
  return base64Url.encode(buffer).replaceAll('=', '');
}

String _codeChallenge(String verifier) {
  final digest = sha256.convert(utf8.encode(verifier));
  return base64Url.encode(digest.bytes).replaceAll('=', '');
}