import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sourceva/main.dart';
import 'package:sourceva/utils/app_constants.dart';

void main() {
  testWidgets('Sourceva home screen renders theme showcase and toggles mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SourcevaApp());
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('Welcome to ${AppConstants.appName}'), findsOneWidget);
    expect(find.text(AppConstants.packageName), findsOneWidget);
    expect(find.text('Brand Palette'), findsOneWidget);
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
  });

  testWidgets('Sourceva home screen adapts layout on tablet width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SourcevaApp());
    await tester.pumpAndSettle();

    expect(find.text('Architecture & Theme'), findsOneWidget);
    expect(find.text('Responsive Layout'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
