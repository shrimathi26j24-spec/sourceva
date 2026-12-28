import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sourceva/data/learning_topics_data.dart';
import 'package:sourceva/main.dart';
import 'package:sourceva/models/learning_topic.dart';
import 'package:sourceva/screens/main_shell_screen.dart';
import 'package:sourceva/screens/onboarding_screen.dart';
import 'package:sourceva/services/progress_controller.dart';
import 'package:sourceva/services/quiz_repository.dart';
import 'package:sourceva/utils/app_constants.dart';
import 'package:sourceva/widgets/sourceva_logo.dart';

void main() {
  test('Quiz JSON asset contains at least 30 valid questions across 8 categories',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final List<QuizQuestionItem> questions =
        await QuizRepository.loadAllQuestions();

    expect(questions.length, greaterThanOrEqualTo(30));
    final Set<String> categories = questions.map((q) => q.categoryId).toSet();
    expect(categories.length, equals(8));

    for (final QuizQuestionItem q in questions) {
      expect(q.options.length, equals(4));
      expect(q.correctIndex, inInclusiveRange(0, 3));
      expect(q.explanation.trim().isNotEmpty, isTrue);
    }
  });

  test('ProgressController calculates average quiz score accurately', () async {
    final ProgressController controller = ProgressController();
    await controller.recordQuizResult(
      category: 'Cat A',
      score: 4,
      total: 4,
    );
    await controller.recordQuizResult(
      category: 'Cat B',
      score: 2,
      total: 4,
    );

    expect(controller.quizzesCompleted, equals(2));
    expect(controller.averageQuizScore, closeTo(75.0, 0.01));
    expect(controller.bestQuizScore, equals(100));

    await controller.resetAllProgress();
    expect(controller.quizzesCompleted, equals(0));
    expect(controller.averageQuizScore, equals(0.0));
  });

  testWidgets('Splash routes through 3 onboarding pages to main shell', (
    WidgetTester tester,
  ) async {
    bool completedSaved = false;

    await tester.pumpWidget(
      SourcevaApp(
        checkOnboardingCompleted: () async => false,
        onCompleteOnboarding: () async => completedSaved = true,
      ),
    );

    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.byType(SourcevaLogo), findsOneWidget);
    expect(find.text(AppConstants.appNameUpper), findsOneWidget);
    expect(find.text(AppConstants.appTagline), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Public Information Sources'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Source Reliability'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Knowledge Testing'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(completedSaved, isTrue);
    expect(find.byType(MainShellScreen), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
  });

  testWidgets('Learn shows 8 categories and Topic Detail supports bookmark/complete/nav',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SourcevaApp(checkOnboardingCompleted: () async => true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('8 Learning Categories'), findsOneWidget);
    expect(LearningTopicsData.topics.length, equals(8));

    // Open Category 1
    await tester.tap(find.text('Introduction to Public Information Sources'));
    await tester.pumpAndSettle();
    expect(find.text('Topic 1 of 8'), findsOneWidget);
    expect(find.text('Simple Explanation'), findsOneWidget);
    expect(find.text('Key Takeaways'), findsOneWidget);

    // Bookmark and mark complete
    await tester.tap(find.byTooltip('Bookmark topic'));
    await tester.pumpAndSettle();
    final Finder completeBtn = find.text('Mark Topic Complete');
    await tester.ensureVisible(completeBtn);
    await tester.tap(completeBtn);
    await tester.pumpAndSettle();
    expect(find.text('Completed · Tap to Unmark'), findsOneWidget);

    // Navigate to Topic 2
    final Finder nextBtn = find.text('Next Topic');
    await tester.ensureVisible(nextBtn);
    await tester.tap(nextBtn);
    await tester.pumpAndSettle();
    expect(find.text('Topic 2 of 8'), findsOneWidget);

    // Return to Profile -> verify bookmark and completion reflected
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Bookmarked Topics (1)'), findsOneWidget);
    expect(find.text('Completed Topics (1)'), findsOneWidget);
  });

  testWidgets('Source Verification Checklist toggles interactively with disclaimer',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SourcevaApp(checkOnboardingCompleted: () async => true),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('References'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dedicated Guides'), findsOneWidget);
    expect(find.text('Official Government Links'), findsOneWidget);

    await tester.tap(find.text('Source Verification Checklist'));
    await tester.pumpAndSettle();
    expect(find.text('Educational Guidance Only'), findsOneWidget);
    expect(find.text('0 / 7 checked'), findsOneWidget);

    await tester.tap(find.text('1. Check the website domain'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 7 checked'), findsOneWidget);
    expect(
      find.text(
        'Partial self-check — keep reviewing the remaining signals before trusting or sharing.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Global Search filters topics, definitions, and shows empty state',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SourcevaApp(checkOnboardingCompleted: () async => true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Lateral Reading');
    await tester.pumpAndSettle();
    expect(find.text('Definitions (1)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzzznonexistent');
    await tester.pumpAndSettle();
    expect(find.text('No results found for "zzzznonexistent"'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Learning Topics (8)'), findsOneWidget);
  });

  testWidgets('Quiz loads local JSON questions and completes Submit -> Results',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SourcevaApp(checkOnboardingCompleted: () async => true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();

    // Start category quiz (4 questions)
    final Finder catQuiz = find.text('Public Information');
    await tester.ensureVisible(catQuiz);
    await tester.tap(catQuiz);
    await tester.pumpAndSettle();
    expect(find.text('1 / 4'), findsOneWidget);

    // Answer all 4 questions using Submit Answer
    for (int i = 0; i < 4; i++) {
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      final Finder submitBtn = find.text('Submit Answer');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      final Finder nextFinder =
          find.text(i == 3 ? 'View Results' : 'Next Question');
      await tester.ensureVisible(nextFinder);
      await tester.tap(nextFinder);
      await tester.pumpAndSettle();
    }

    expect(find.text('Quiz Complete!'), findsOneWidget);
    expect(find.text('Final Score'), findsOneWidget);
    expect(find.text('Retake Quiz'), findsOneWidget);
    expect(find.text('Return to Home'), findsOneWidget);
  });

  testWidgets('Government Info Guide displays all 7 sections and official links',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SourcevaApp(checkOnboardingCompleted: () async => true),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('References'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Government Information Guide'));
    await tester.pumpAndSettle();

    expect(find.text('Government Departments'), findsOneWidget);
    expect(find.text('Government Portals'), findsOneWidget);
    expect(find.text('Public Service Information'), findsOneWidget);
    expect(find.text('Application Procedures'), findsOneWidget);
    expect(find.text('Eligibility Requirements'), findsOneWidget);
    expect(find.text('Required Documents'), findsOneWidget);
    expect(find.text('Application Status Information'), findsOneWidget);
    expect(find.text('Verified Official Reference Links'), findsOneWidget);
    expect(find.text('National Portal of India'), findsOneWidget);
  });

  testWidgets('Reference bookmarking syncs with Profile and can be removed',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SourcevaApp(checkOnboardingCompleted: () async => true),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('References'),
      ),
    );
    await tester.pumpAndSettle();

    // Bookmark the first official government link
    final Finder bookmarkBtn = find.byTooltip('Bookmark reference').first;
    await tester.ensureVisible(bookmarkBtn);
    await tester.tap(bookmarkBtn);
    await tester.pumpAndSettle();
    expect(find.text('Saved (1)'), findsOneWidget);

    // Filter References to Saved only
    final Finder savedChip = find.text('Saved (1)');
    await tester.ensureVisible(savedChip);
    await tester.pumpAndSettle();
    await tester.tap(savedChip);
    await tester.pumpAndSettle();
    expect(find.text('National Portal of India'), findsOneWidget);

    // Check Profile -> Saved References (1), then remove it
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Saved References (1)'), findsOneWidget);
    expect(find.text('National Portal of India'), findsOneWidget);

    final Finder removeBtn = find.byTooltip('Remove saved reference');
    await tester.ensureVisible(removeBtn);
    await tester.tap(removeBtn);
    await tester.pumpAndSettle();
    expect(find.text('Saved References (0)'), findsOneWidget);
  });

  testWidgets('All 5 tabs render without overflow on compact phone (360x780)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      SourcevaApp(checkOnboardingCompleted: () async => true),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final String tab in ['Learn', 'Quiz', 'References', 'Profile', 'Home']) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('All 5 tabs render without overflow on tablet (900x1200)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      SourcevaApp(checkOnboardingCompleted: () async => true),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final String tab in ['Learn', 'Quiz', 'References', 'Profile', 'Home']) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
