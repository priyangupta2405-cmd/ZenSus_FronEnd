import 'package:flutter/foundation.dart';

import 'auth_window_delegate_stub.dart'
    if (dart.library.html) 'auth_window_delegate_web.dart'
    if (dart.library.io) 'auth_window_delegate_desktop.dart' as platform;

/// Opens the sign-in and registration flow in its own window (desktop or browser popup).
class AuthWindow {
  static const signIn = 'sign-in';
  static const register = 'register';

  /// True when this view is the separate sign-in or registration window.
  static bool separate = false;

  static bool get _desktopMultiWindow =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS);

  static bool get supported => kIsWeb || _desktopMultiWindow;

  static String? routeFromArguments(List<String> args) {
    if (args.length < 3 || args.first != 'multi_window') {
      return null;
    }
    final route = args[2];
    if (route == signIn || route == register) {
      return route;
    }
    return null;
  }

  /// Web popup entry: `/?auth=sign-in` or `/?auth=register`.
  static String? routeFromWebUri(Uri uri) {
    final route = uri.queryParameters['auth'];
    if (route == signIn || route == register) {
      return route;
    }
    return null;
  }

  static String titleFor(String route) {
    return route == register ? 'Create account' : 'Sign in';
  }

  static String webAuthUrl(String route) {
    final base = Uri.base;
    final path = base.path.isEmpty ? '/' : base.path;
    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: path,
      queryParameters: {'auth': route},
    ).toString();
  }

  static Future<void> prepare(String route) {
    if (!kIsWeb && !_desktopMultiWindow) {
      return Future.value();
    }
    return platform.authWindowPlatformPrepare(route);
  }

  static Future<bool> open(String route) {
    if (!supported) {
      return Future.value(false);
    }
    return platform.authWindowPlatformOpen(route);
  }

  static Future<void> close() {
    if (!kIsWeb && !_desktopMultiWindow) {
      return Future.value();
    }
    return platform.authWindowPlatformClose();
  }

  static Future<void> setTitle(String title) {
    if (!separate) {
      return Future.value();
    }
    return platform.authWindowPlatformSetTitle(title);
  }
}