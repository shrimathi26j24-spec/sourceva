import 'package:material_ui/material_ui.dart';

/// Immutable data model representing a single onboarding slide.
class OnboardingItem {
  const OnboardingItem({
    required this.badge,
    required this.title,
    required this.description,
    required this.highlights,
    required this.primaryIcon,
    required this.topAccentIcon,
    required this.bottomAccentIcon,
  });

  final String badge;
  final String title;
  final String description;
  final List<String> highlights;
  final IconData primaryIcon;
  final IconData topAccentIcon;
  final IconData bottomAccentIcon;
}
