import 'package:material_ui/material_ui.dart';

import 'screens/splash_screen.dart';
import 'utils/app_constants.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SourcevaApp());
}

class SourcevaApp extends StatefulWidget {
  const SourcevaApp({
    super.key,
    this.checkOnboardingCompleted,
    this.onCompleteOnboarding,
  });

  final Future<bool> Function()? checkOnboardingCompleted;
  final Future<void> Function()? onCompleteOnboarding;

  @override
  State<SourcevaApp> createState() => _SourcevaAppState();
}

class _SourcevaAppState extends State<SourcevaApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      themeAnimationDuration: AppTheme.animationMedium,
      themeAnimationCurve: Curves.easeInOutCubic,
      home: SplashScreen(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
        checkOnboardingCompleted: widget.checkOnboardingCompleted,
        onCompleteOnboarding: widget.onCompleteOnboarding,
      ),
    );
  }
}
