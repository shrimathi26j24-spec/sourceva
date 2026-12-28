import 'package:material_ui/material_ui.dart';

import '../services/progress_controller.dart';
import '../utils/app_theme.dart';
import 'home_screen.dart';
import 'learn_screen.dart';
import 'onboarding_screen.dart';
import 'profile_screen.dart';
import 'quiz_screen.dart';
import 'references_screen.dart';

/// Main application shell hosting the five functional bottom navigation tabs:
/// Home, Learn, Quiz, References, and Profile.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.progress,
    this.onCompleteOnboarding,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final ProgressController? progress;
  final Future<void> Function()? onCompleteOnboarding;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen>
    with SingleTickerProviderStateMixin {
  late final ProgressController _progress;
  late final bool _ownsProgress;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsProgress = widget.progress == null;
    _progress = widget.progress ?? ProgressController();
    _progress.load();

    _fadeController = AnimationController(
      vsync: this,
      duration: AppTheme.animationFast,
      value: 1.0,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    if (_ownsProgress) {
      _progress.dispose();
    }
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    setState(() => _selectedIndex = index);
    _fadeController.forward(from: 0.65);
  }

  void _replayOnboarding() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: AppTheme.animationMedium,
        pageBuilder: (context, animation, secondaryAnimation) =>
            OnboardingScreen(
          isDarkMode: widget.isDarkMode,
          onToggleTheme: widget.onToggleTheme,
          onCompleteOnboarding: widget.onCompleteOnboarding,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      HomeScreen(
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
        progress: _progress,
        onNavigateToTab: _selectTab,
      ),
      LearnScreen(progress: _progress),
      QuizScreen(
        progress: _progress,
        onReturnHome: () => _selectTab(0),
      ),
      ReferencesScreen(progress: _progress),
      ProfileScreen(
        progress: _progress,
        onToggleTheme: widget.onToggleTheme,
        onReplayOnboarding: _replayOnboarding,
      ),
    ];

    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: IndexedStack(
          index: _selectedIndex,
          children: tabs,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Learn',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz_rounded),
            label: 'Quiz',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks_rounded),
            label: 'References',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
