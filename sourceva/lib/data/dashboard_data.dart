import '../models/dashboard_models.dart';

/// Curated offline daily learning tips for the Sourceva Home Dashboard.
class DashboardData {
  DashboardData._();

  static const List<DailyTip> dailyTips = [
    DailyTip(
      id: 'tip_1',
      label: 'Daily Tip · Verify',
      tip: 'Always check the publication date first—accurate facts from years ago can still mislead in a current discussion.',
      sourceNote: 'Sourceva Research Habit',
    ),
    DailyTip(
      id: 'tip_2',
      label: 'Daily Tip · Find',
      tip: 'Use "About" and "Methodology" pages to see who funds, publishes, and reviews a public information portal.',
      sourceNote: 'Source Evaluation Guide',
    ),
    DailyTip(
      id: 'tip_3',
      label: 'Daily Tip · Understand',
      tip: 'When a chart looks dramatic, inspect the Y-axis scale and units before accepting the headline takeaway.',
      sourceNote: 'Data Literacy Basics',
    ),
    DailyTip(
      id: 'tip_4',
      label: 'Daily Tip · Cross-Check',
      tip: 'Confirm viral public claims against at least two independent, reputable sources before sharing them with others.',
      sourceNote: 'Lateral Reading Practice',
    ),
  ];
}
