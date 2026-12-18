import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config/google_auth_config.dart';
import 'google_auth_desktop_stub.dart'
    if (dart.library.io) 'google_auth_desktop.dart' as desktop;
import 'google_auth_exception.dart';

export 'google_auth_exception.dart';

class GoogleAuth {
  static bool _pluginReady = false;

  static Future<String?> obtainIdToken() {
    if (GoogleAuthConfig.clientId.isEmpty) {
      throw GoogleAuthException(
        'Google Sign-In is not configured. Run with --dart-define=GOOGLE_CLIENT_ID=your-client-id',
      );
    }
    if (!kIsWeb && desktop.googleAuthUseDesktopFlow()) {
      return desktop.googleAuthDesktopIdToken();
    }
    return _pluginIdToken();
  }

  static Future<void> signOut() async {
    if (!_pluginReady) {
      return;
    }
    await GoogleSignIn.instance.signOut();
  }

  static Future<void> _ensurePluginReady() async {
    if (_pluginReady) {
      return;
    }
    if (kIsWeb) {
      await GoogleSignIn.instance.initialize(
        clientId: GoogleAuthConfig.clientId,
      );
    } else {
      await GoogleSignIn.instance.initialize(
        serverClientId: GoogleAuthConfig.clientId,
      );
    }
    _pluginReady = true;
  }

  static Future<String?> _pluginIdToken() async {
    await _ensurePluginReady();
    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw GoogleAuthException(
        'Google sign-in is not supported in this browser view.',
      );
    }
    try {
      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final String? idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw GoogleAuthException(
          'Google did not return an ID token. Use a Web OAuth client ID as GOOGLE_CLIENT_ID.',
        );
      }
      return idToken;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      final description = error.description;
      throw GoogleAuthException(
        description == null || description.isEmpty
            ? 'Google sign-in failed'
            : description,
      );
    }
  }
}