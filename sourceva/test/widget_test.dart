import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sourceva/main.dart';
import 'package:sourceva/screens/main_shell_screen.dart';
import 'package:sourceva/screens/onboarding_screen.dart';
import 'package:sourceva/utils/app_constants.dart';
import 'package:sourceva/widgets/page_indicator.dart';
import 'package:sourceva/widgets/sourceva_logo.dart';

void main() {
  testWidgets('Splash routes through all 3 onboarding pages to main shell', (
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

    // Page 2: Source Reliability
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Source Reliability'), findsOneWidget);

    // Page 3: Knowledge Testing
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Knowledge Testing'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Complete onboarding -> MainShellScreen
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(completedSaved, isTrue);
    expect(find.byType(MainShellScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Skip saves onboarding completion and routes to main shell', (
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
    expect(find.byType(MainShellScreen), findsOneWidget);
  });

  testWidgets('Bottom nav switches 5 tabs and preserves user progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      SourcevaApp(
        checkOnboardingCompleted: () async => true,
      ),
    );
    await tester.pumpAndSettle();

    // Verify all 5 bottom navigation destinations exist
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('References'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Mark first topic complete on Home
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as Complete'));
    await tester.pumpAndSettle();
    expect(find.text('25%'), findsOneWidget);

    // Switch to Learn tab -> progress preserved
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(
      find.text('1 of 4 lessons completed across public source literacy.'),
      findsOneWidget,
    );

    // Switch to Quiz tab -> answer first question
    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 5'), findsOneWidget);
    await tester.tap(
      find.text(
        'An official agency domain with verifiable contact and disclosure pages',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('Next Question'), findsOneWidget);

    // Switch to References tab -> bookmark first guide
    await tester.tap(find.text('References'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmark guide').first);
    await tester.pumpAndSettle();
    expect(find.text('Saved (1)'), findsOneWidget);

    // Switch to Profile tab -> shared progress reflected
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Sourceva Learner'), findsOneWidget);
    expect(find.text('1/4'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    // Switch back to Quiz tab -> active quiz state preserved
    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);

    // Switch back to Home -> test Quiz Shortcut & Reference Shortcut navigation
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Quiz Shortcut'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quiz Shortcut'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 5'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reference'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reference'));
    await tester.pumpAndSettle();
    expect(find.text('Saved (1)'), findsOneWidget);
  });

  testWidgets('Main shell adapts cleanly on tablet width', (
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

    expect(find.text('Learning Categories'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
