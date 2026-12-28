import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sourceva/main.dart';
import 'package:sourceva/screens/home_screen.dart';
import 'package:sourceva/screens/onboarding_screen.dart';
import 'package:sourceva/utils/app_constants.dart';
import 'package:sourceva/widgets/sourceva_logo.dart';

void main() {
  testWidgets('Splash screen shows branding and routes to onboarding', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      SourcevaApp(
        checkOnboardingCompleted: () async => false,
      ),
    );

    // Mid-animation splash checks
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.byType(SourcevaLogo), findsOneWidget);
    expect(find.text(AppConstants.appNameUpper), findsOneWidget);
    expect(find.text(AppConstants.appTagline), findsOneWidget);

    // Finish splash animation and route transition
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Continue from onboarding to home
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Splash screen routes directly to home when onboarding is done', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      SourcevaApp(
        checkOnboardingCompleted: () async => true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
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

    await tester.pumpWidget(
      SourcevaApp(
        checkOnboardingCompleted: () async => true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Architecture & Theme'), findsOneWidget);
    expect(find.text('Responsive Layout'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
