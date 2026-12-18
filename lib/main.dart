import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'screens/sign_in_page.dart';
import 'screens/sign_up_page.dart';
import 'screens/zensus_portal.dart';
import 'services/auth_window.dart';
import 'theme/zensus_theme.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  String? route = AuthWindow.routeFromArguments(args);
  if (kIsWeb) {
    route ??= AuthWindow.routeFromWebUri(Uri.base);
  }
  if (route != null) {
    AuthWindow.separate = true;
    await AuthWindow.prepare(route);
    runApp(ZenSusApp(home: _authHome(route)));
    return;
  }
  runApp(const ZenSusApp());
}

Widget _authHome(String route) {
  if (route == AuthWindow.register) {
    return const SignUpPage();
  }
  return const SignInPage();
}

class ZenSusApp extends StatelessWidget {
  const ZenSusApp({super.key, this.home});

  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZensusTech',
      debugShowCheckedModeBanner: false,
      theme: buildZensusTheme(),
      home: home ?? const ZensusPortal(),
    );
  }
}