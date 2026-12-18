import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/legacy.dart';

import 'auth_window.dart';

bool authWindowPlatformSupported() => true;

Future<void> authWindowPlatformPrepare(String route) async {
  await windowManager.ensureInitialized();
  final current = await WindowController.fromCurrentEngine();
  await current.setWindowMethodHandler((call) async {
    if (call.method == 'focus') {
      await windowManager.show();
      await windowManager.focus();
      return true;
    }
    throw MissingPluginException(call.method);
  });
  await windowManager.waitUntilReadyToShow(
    WindowOptions(
      size: const Size(1100, 780),
      minimumSize: const Size(480, 700),
      center: true,
      title: AuthWindow.titleFor(route),
    ),
    () {
      windowManager.show().then((_) => windowManager.focus());
    },
  );
}

Future<bool> authWindowPlatformOpen(String route) async {
  final windows = await WindowController.getAll();
  for (final window in windows) {
    if (window.arguments == route) {
      await window.show();
      try {
        await window.invokeMethod('focus');
      } catch (_) {}
      return true;
    }
  }
  final controller = await WindowController.create(
    WindowConfiguration(
      hiddenAtLaunch: true,
      arguments: route,
    ),
  );
  await controller.show();
  return true;
}

Future<void> authWindowPlatformClose() {
  return windowManager.close();
}

Future<void> authWindowPlatformSetTitle(String title) {
  return windowManager.setTitle(title);
}