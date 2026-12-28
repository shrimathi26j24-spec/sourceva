import 'package:material_ui/material_ui.dart';

import '../services/app_preferences_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/sourceva_logo.dart';
import 'home_screen.dart';

/// Initial onboarding destination shown to first-time users after the splash screen.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.onCompleteOnboarding,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final Future<void> Function()? onCompleteOnboarding;

  Future<void> _continueToHome(BuildContext context) async {
    if (onCompleteOnboarding != null) {
      await onCompleteOnboarding!();
    } else {
      await AppPreferencesService.instance.setOnboardingCompleted(true);
    }
    if (!context.mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: AppTheme.animationMedium,
        pageBuilder: (context, animation, secondaryAnimation) => HomeScreen(
          isDarkMode: isDarkMode,
          onToggleTheme: onToggleTheme,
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
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return ResponsiveContainer(
              maxWidth: 540,
              child: Padding(
                padding: Responsive.pagePadding(constraints.maxWidth),
                child: Column(
                  children: [
                    const Spacer(),
                    const AnimatedEntrance(
                      child: SourcevaLogo(size: 96),
                    ),
                    const SizedBox(height: 28),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 90),
                      child: Text(
                        AppConstants.appNameUpper,
                        style: textTheme.headlineMedium?.copyWith(
                          letterSpacing: 3.2,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 160),
                      child: Text(
                        AppConstants.appTagline,
                        textAlign: TextAlign.center,
                        style: textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 220),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainer,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusLarge),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.darkGreen,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.verified_user_rounded,
                                color: AppColors.lightGreen,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Explore reliable information, verify sources clearly, and build lasting understanding.',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 280),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _continueToHome(context),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Get Started'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
