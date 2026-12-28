import 'package:material_ui/material_ui.dart';

import '../services/app_preferences_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/app_theme.dart';
import '../widgets/sourceva_logo.dart';
import 'main_shell_screen.dart';
import 'onboarding_screen.dart';

/// Animated launch screen displaying the Sourceva logo, wordmark, and tagline,
/// then automatically routing to Onboarding or Home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.duration = const Duration(milliseconds: 2400),
    this.checkOnboardingCompleted,
    this.onCompleteOnboarding,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final Duration duration;
  final Future<bool> Function()? checkOnboardingCompleted;
  final Future<void> Function()? onCompleteOnboarding;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _haloScale;
  late final Animation<double> _haloOpacity;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _taglineOpacity;
  late final Animation<Offset> _taglineSlide;
  late final Animation<double> _progress;

  Future<bool>? _onboardingFuture;
  bool _hasNavigated = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.28, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.68, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOutBack),
      ),
    );

    _haloScale = Tween<double>(begin: 0.85, end: 1.38).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.12, 0.68, curve: Curves.easeOutCubic),
      ),
    );
    _haloOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.0, end: 0.34), weight: 40),
      TweenSequenceItem(tween: Tween<double>(begin: 0.34, end: 0.0), weight: 60),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.12, 0.72, curve: Curves.easeInOut),
      ),
    );

    _titleOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.24, 0.5, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.24, 0.54, curve: Curves.easeOutCubic),
      ),
    );

    _taglineOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 0.68, curve: Curves.easeOut),
    );
    _taglineSlide = Tween<Offset>(
      begin: const Offset(0, 14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    _progress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.96, curve: Curves.easeInOutCubic),
    );

    _onboardingFuture = widget.checkOnboardingCompleted != null
        ? widget.checkOnboardingCompleted!()
        : AppPreferencesService.instance.hasCompletedOnboarding();

    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _navigateNext();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => _navigateNext());
    } else {
      _controller.forward();
    }
  }

  Future<void> _navigateNext() async {
    if (_hasNavigated || !mounted) {
      return;
    }
    _hasNavigated = true;

    bool completed = false;
    try {
      completed = await (_onboardingFuture ?? Future<bool>.value(false));
    } catch (_) {
      completed = false;
    }

    if (!mounted) {
      return;
    }

    final Widget destination = completed
        ? MainShellScreen(
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme,
            onCompleteOnboarding: widget.onCompleteOnboarding,
          )
        : OnboardingScreen(
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme,
            onCompleteOnboarding: widget.onCompleteOnboarding,
          );

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: AppTheme.animationMedium,
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.heroGradient,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Decorative ambient circles
            Positioned(
              top: -90,
              right: -70,
              child: _AmbientCircle(
                size: 260,
                color: AppColors.lightGreen.withValues(alpha: 0.1),
              ),
            ),
            Positioned(
              bottom: -110,
              left: -80,
              child: _AmbientCircle(
                size: 300,
                color: AppColors.freshGreen.withValues(alpha: 0.12),
              ),
            ),

            // Main animated splash content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 28,
                ),
                child: Column(
                  children: [
                    const Spacer(),
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (BuildContext context, Widget? child) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 148,
                              height: 148,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Transform.scale(
                                    scale: _haloScale.value,
                                    child: Opacity(
                                      opacity: _haloOpacity.value,
                                      child: Container(
                                        width: 120,
                                        height: 120,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.lightGreen,
                                            width: 2.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Opacity(
                                    opacity: _logoOpacity.value,
                                    child: Transform.scale(
                                      scale: _logoScale.value,
                                      child: const SourcevaLogo(size: 112),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 28),
                            Opacity(
                              opacity: _titleOpacity.value,
                              child: Transform.translate(
                                offset: _titleSlide.value,
                                child: Text(
                                  AppConstants.appNameUpper,
                                  textAlign: TextAlign.center,
                                  style: textTheme.displaySmall?.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 5.0,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Opacity(
                              opacity: _taglineOpacity.value,
                              child: Transform.translate(
                                offset: _taglineSlide.value,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightGreen
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.lightGreen
                                          .withValues(alpha: 0.28),
                                    ),
                                  ),
                                  child: Text(
                                    AppConstants.appTagline,
                                    textAlign: TextAlign.center,
                                    style: textTheme.titleSmall?.copyWith(
                                      color: AppColors.lightGreen,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const Spacer(),
                    AnimatedBuilder(
                      animation: _progress,
                      builder: (BuildContext context, Widget? child) {
                        return SizedBox(
                          width: 140,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: _progress.value,
                              minHeight: 4,
                              backgroundColor:
                                  AppColors.white.withValues(alpha: 0.18),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.lightGreen,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientCircle extends StatelessWidget {
  const _AmbientCircle({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
