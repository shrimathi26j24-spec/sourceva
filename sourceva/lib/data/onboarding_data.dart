import 'package:material_ui/material_ui.dart';

import '../models/onboarding_item.dart';

/// Static onboarding slides introducing Sourceva's core workflow.
class OnboardingData {
  OnboardingData._();

  static const List<OnboardingItem> items = [
    OnboardingItem(
      badge: '01 · FIND',
      title: 'Public Information Sources',
      description:
          'Discover official portals, public records, and open datasets organized clearly so you can locate trustworthy information faster.',
      highlights: [
        'Official portals',
        'Open datasets',
        'Clear summaries',
      ],
      primaryIcon: Icons.public_rounded,
      topAccentIcon: Icons.manage_search_rounded,
      bottomAccentIcon: Icons.menu_book_rounded,
    ),
    OnboardingItem(
      badge: '02 · VERIFY',
      title: 'Source Reliability',
      description:
          'Evaluate credibility signals, publisher details, and verification cues to distinguish dependable sources from misleading claims.',
      highlights: [
        'Verified origins',
        'Credibility cues',
        'Fact-check steps',
      ],
      primaryIcon: Icons.verified_user_rounded,
      topAccentIcon: Icons.fact_check_rounded,
      bottomAccentIcon: Icons.shield_rounded,
    ),
    OnboardingItem(
      badge: '03 · UNDERSTAND',
      title: 'Knowledge Testing',
      description:
          'Reinforce what you learn with bite-sized quizzes and real-world scenarios that sharpen your research and verification skills.',
      highlights: [
        'Quick quizzes',
        'Real scenarios',
        'Skill progress',
      ],
      primaryIcon: Icons.quiz_rounded,
      topAccentIcon: Icons.lightbulb_rounded,
      bottomAccentIcon: Icons.emoji_events_rounded,
    ),
  ];
}
