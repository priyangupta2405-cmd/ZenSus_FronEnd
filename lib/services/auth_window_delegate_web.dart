// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

import 'auth_window.dart';

bool authWindowPlatformSupported() => true;

Future<void> authWindowPlatformPrepare(String route) async {
  html.document.title = AuthWindow.titleFor(route);
}

Future<bool> authWindowPlatformOpen(String route) async {
  final target = AuthWindow.webAuthUrl(route);
  const features = 'width=1100,height=780,left=80,top=40,resizable=yes,scrollbars=yes';
  final name = 'zensus_$route';
  final popup = html.window.open(target, name, features);
  return popup != null;
}

Future<void> authWindowPlatformClose() async {
  html.window.close();
}

Future<void> authWindowPlatformSetTitle(String title) async {
  html.document.title = title;
}