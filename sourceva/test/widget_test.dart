import 'package:flutter_test/flutter_test.dart';

import 'package:sourceva/main.dart';
import 'package:sourceva/utils/app_constants.dart';

void main() {
  testWidgets('Sourceva home screen renders setup summary', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SourcevaApp());

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('Welcome to ${AppConstants.appName}'), findsOneWidget);
    expect(find.text(AppConstants.packageName), findsOneWidget);
    expect(find.text('Material Design 3 (Light & Dark themes)'), findsOneWidget);
  });
}
