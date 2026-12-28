import 'package:material_ui/material_ui.dart';

/// Brand and semantic color tokens for Sourceva.
/// Palette: Dark Green, White, and Light Green.
class AppColors {
  AppColors._();

  // Core brand colors
  static const Color darkGreen = Color(0xFF1B4332);
  static const Color deepGreen = Color(0xFF0F2D20);
  static const Color primaryGreen = Color(0xFF2D6A4F);
  static const Color emeraldAccent = Color(0xFF40916C);
  static const Color freshGreen = Color(0xFF52B788);
  static const Color lightGreen = Color(0xFFD8F3DC);
  static const Color softMint = Color(0xFFEBF7EE);
  static const Color mintBorder = Color(0xFFCDE6D3);

  // Light neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF5FAF6);
  static const Color textPrimary = Color(0xFF12261D);
  static const Color textSecondary = Color(0xFF4B6357);

  // Dark neutrals
  static const Color darkBackground = Color(0xFF0B1812);
  static const Color darkSurface = Color(0xFF12241C);
  static const Color darkSurfaceElevated = Color(0xFF1A3227);
  static const Color darkBorder = Color(0xFF274738);
  static const Color darkTextPrimary = Color(0xFFECF6F0);
  static const Color darkTextSecondary = Color(0xFFA3BFB0);

  // Semantic accents
  static const Color error = Color(0xFFBA1A1A);
  static const Color darkError = Color(0xFFFFB4AB);

  // Signature dark-green gradient
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepGreen, darkGreen, primaryGreen],
  );
}
