import 'package:flutter/material.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('theme toggle switches between light and dark labels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PropertyPlannerApp());

    expect(find.text('HomeBuy Compare'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('Monthly expenses'), findsWidgets);

    await tester.tap(find.text('Dark mode'));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Light mode'), findsOneWidget);
  });

  testWidgets('single property mode shows expense input and long-term charts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PropertyPlannerApp());

    await tester.tap(find.text('Single property'));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Monthly expenses'), findsWidgets);
    expect(find.text('Equity ownership over time'), findsOneWidget);
    expect(find.text('Debt remaining over time'), findsOneWidget);
    expect(find.text('Interest cost over time'), findsOneWidget);
    expect(find.text('Estimated property value over time'), findsOneWidget);
  });
}
