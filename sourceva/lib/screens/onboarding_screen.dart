import 'package:material_ui/material_ui.dart';

import '../data/onboarding_data.dart';
import '../models/onboarding_item.dart';
import '../services/app_preferences_service.dart';
import '../utils/app_constants.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/onboarding_page_content.dart';
import '../widgets/page_indicator.dart';
import '../widgets/sourceva_logo.dart';
import 'main_shell_screen.dart';

/// Three-step onboarding flow explaining public information sources,
/// source reliability, and knowledge testing.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.onCompleteOnboarding,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final Future<void> Function()? onCompleteOnboarding;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final List<OnboardingItem> _items = OnboardingData.items;

  int _currentPage = 0;
  bool _isCompleting = false;

  bool get _isLastPage => _currentPage == _items.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: AppTheme.animationMedium,
      curve: Curves.easeOutCubic,
    );
  }

  void _handleNext() {
    if (_isLastPage) {
      _completeAndNavigate();
    } else {
      _goToPage(_currentPage + 1);
    }
  }

  Future<void> _completeAndNavigate() async {
    if (_isCompleting) {
      return;
    }
    setState(() => _isCompleting = true);

    try {
      if (widget.onCompleteOnboarding != null) {
        await widget.onCompleteOnboarding!();
      } else {
        await AppPreferencesService.instance.setOnboardingCompleted(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isCompleting = false);
      }
    }

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: AppTheme.animationMedium,
        pageBuilder: (context, animation, secondaryAnimation) =>
            MainShellScreen(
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
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 680,
          child: Column(
            children: [
              // Top header with compact brand mark and Skip button
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
                child: Row(
                  children: [
                    const SourcevaLogo(size: 36, showSurface: false),
                    const SizedBox(width: 8),
                    Text(
                      AppConstants.appNameUpper,
                      style: textTheme.titleSmall?.copyWith(
                        letterSpacing: 2.2,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.primary,
                      ),
                    ),
                    const Spacer(),
                    AnimatedOpacity(
                      opacity: _isLastPage ? 0.0 : 1.0,
                      duration: AppTheme.animationFast,
                      child: IgnorePointer(
                        ignoring: _isLastPage || _isCompleting,
                        child: TextButton(
                          onPressed: _completeAndNavigate,
                          child: const Text('Skip'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Swipeable onboarding pages
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _items.length,
                  physics: const BouncingScrollPhysics(),
                  onPageChanged: (int index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (BuildContext context, int index) {
                    return OnboardingPageContent(
                      item: _items[index],
                      isActive: index == _currentPage,
                    );
                  },
                ),
              ),

              // Bottom page indicator and Next / Get Started action
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Row(
                  children: [
                    PageIndicator(
                      count: _items.length,
                      currentIndex: _currentPage,
                      onDotTap: _isCompleting ? null : _goToPage,
                    ),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: AppTheme.animationFast,
                      transitionBuilder: (
                        Widget child,
                        Animation<double> animation,
                      ) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.08, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: _isLastPage
                          ? FilledButton.icon(
                              key: const ValueKey<String>('get_started'),
                              onPressed:
                                  _isCompleting ? null : _completeAndNavigate,
                              icon: const Icon(Icons.check_rounded, size: 18),
                              label: const Text('Get Started'),
                            )
                          : FilledButton.icon(
                              key: const ValueKey<String>('next'),
                              onPressed: _isCompleting ? null : _handleNext,
                              iconAlignment: IconAlignment.end,
                              icon: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                              ),
                              label: const Text('Next'),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
