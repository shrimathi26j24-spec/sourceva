import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sourceva/main.dart';
import 'package:sourceva/screens/home_screen.dart';
import 'package:sourceva/screens/onboarding_screen.dart';
import 'package:sourceva/utils/app_constants.dart';
import 'package:sourceva/widgets/page_indicator.dart';
import 'package:sourceva/widgets/sourceva_logo.dart';

void main() {
  testWidgets('Splash routes through all 3 onboarding pages to home', (
    WidgetTester tester,
  ) async {
    bool completedSaved = false;

    await tester.pumpWidget(
      SourcevaApp(
        checkOnboardingCompleted: () async => false,
        onCompleteOnboarding: () async {
          completedSaved = true;
        },
      ),
    );

    // Mid-animation splash checks
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.byType(SourcevaLogo), findsOneWidget);
    expect(find.text(AppConstants.appNameUpper), findsOneWidget);
    expect(find.text(AppConstants.appTagline), findsOneWidget);

    // Page 1: Public Information Sources
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(PageIndicator), findsOneWidget);
    expect(find.text('Public Information Sources'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Page 2: Source Reliability
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Source Reliability'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Page 3: Knowledge Testing
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Knowledge Testing'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Complete onboarding
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(completedSaved, isTrue);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Skip saves onboarding completion and routes to home', (
    WidgetTester tester,
  ) async {
    bool completedSaved = false;

    await tester.pumpWidget(
      SourcevaApp(
        checkOnboardingCompleted: () async => false,
        onCompleteOnboarding: () async {
          completedSaved = true;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(completedSaved, isTrue);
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
