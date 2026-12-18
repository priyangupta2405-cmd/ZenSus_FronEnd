import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zensus_frontend/main.dart';

void main() {
  testWidgets('portal shows the ZensusTech brand', (tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZenSusApp());

    expect(find.text('ZensusTech'), findsWidgets);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
