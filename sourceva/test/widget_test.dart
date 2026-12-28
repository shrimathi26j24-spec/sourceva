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

  testWidgets('Home dashboard renders all sections and interactive controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      SourcevaApp(
        checkOnboardingCompleted: () async => true,
      ),
    );
    await tester.pumpAndSettle();

    // Welcome, progress, shortcuts, categories, featured topics, daily tips
    expect(find.text('Welcome back!'), findsOneWidget);
    expect(find.text('Learning Progress'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Quiz Shortcut'), findsOneWidget);
    expect(find.text('Reference'), findsOneWidget);
    expect(find.text('Learning Categories'), findsOneWidget);
    expect(find.text('Featured Topics'), findsOneWidget);
    expect(find.text('Daily Tips'), findsOneWidget);

    // Mark first featured topic complete via Continue button
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Mark as Complete'), findsOneWidget);
    await tester.tap(find.text('Mark as Complete'));
    await tester.pumpAndSettle();
    expect(find.text('25%'), findsOneWidget);

    // Filter topics with search bar
    await tester.enterText(find.byType(TextField), 'Lateral');
    await tester.pumpAndSettle();
    expect(find.text('1 available'), findsOneWidget);
    expect(find.text('Lateral Reading for Fast Fact-Checks'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('4 available'), findsOneWidget);

    // Cycle daily tip
    final Finder nextTipFinder = find.text('Next tip');
    await tester.ensureVisible(nextTipFinder);
    await tester.tap(nextTipFinder);
    await tester.pumpAndSettle();
    expect(find.text('Daily Tip · Find'), findsOneWidget);

    // Theme toggle
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
  });

  testWidgets('Home dashboard adapts layout on tablet width', (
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
    expect(find.text('Featured Topics'), findsOneWidget);
    expect(find.text('Daily Tips'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
