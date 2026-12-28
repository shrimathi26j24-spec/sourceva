import 'package:material_ui/material_ui.dart';

import '../models/content_models.dart';

/// Curated offline quiz questions and reference checklists for Sourceva.
class ContentData {
  ContentData._();

  static const List<QuizQuestion> quizQuestions = [
    QuizQuestion(
      id: 'q1',
      category: 'Public Sources',
      question:
          'Which detail is the strongest first signal that a webpage is an official public portal?',
      options: [
        'It uses bright colors and large headlines',
        'An official agency domain with verifiable contact and disclosure pages',
        'It has many social media share buttons',
        'It asks you to forward the link quickly',
      ],
      correctIndex: 1,
      explanation:
          'Official domains backed by transparent agency details and legal disclosures are core authenticity signals.',
    ),
    QuizQuestion(
      id: 'q2',
      category: 'Verification',
      question: 'What does "lateral reading" mean when checking a source?',
      options: [
        'Reading only the first and last sentences',
        'Leaving the page briefly to see what independent trusted sources say about it',
        'Scanning only the images and captions',
        'Reading the comments section before the article',
      ],
      correctIndex: 1,
      explanation:
          'Lateral reading helps verify a publisher’s reputation and claims using external, independent sources.',
    ),
    QuizQuestion(
      id: 'q3',
      category: 'Open Data',
      question:
          'Before interpreting numbers in an open dataset, what should you read first?',
      options: [
        'Only the highest value in the spreadsheet',
        'The data dictionary and methodology notes',
        'Social media summaries of the chart',
        'The file size and download speed',
      ],
      correctIndex: 1,
      explanation:
          'Methodology notes clarify definitions, time windows, units, and known limitations in the dataset.',
    ),
    QuizQuestion(
      id: 'q4',
      category: 'Citations',
      question:
          'Why is it valuable to click through secondary articles to the primary source?',
      options: [
        'To confirm the summary reflects the original context and data accurately',
        'Because secondary articles are never useful',
        'To avoid reading publication dates',
        'To skip checking who wrote the report',
      ],
      correctIndex: 0,
      explanation:
          'Tracing back to the primary report ensures quotes, numbers, and conclusions weren’t distorted or taken out of context.',
    ),
    QuizQuestion(
      id: 'q5',
      category: 'Verification',
      question:
          'Why should you check the publication date even when facts seem accurate?',
      options: [
        'Older dates automatically prove a source is fake',
        'Accurate data from years ago can still mislead in a current discussion',
        'Dates are only required on printed books',
        'Modern articles never cite older research',
      ],
      correctIndex: 1,
      explanation:
          'Context and timeliness matter—outdated statistics may no longer reflect current reality.',
    ),
  ];

  static const List<ReferenceGuide> referenceGuides = [
    ReferenceGuide(
      id: 'ref_portal_checklist',
      category: 'Checklist',
      title: 'Official Portal Domain Checklist',
      summary:
          'Quick verification steps to confirm you are reading an authentic public information portal.',
      checklist: [
        'Inspect the full domain name for misspellings or look-alike endings.',
        'Locate the issuing agency name, office address, and official contact page.',
        'Check for a visible Last Updated date and publication archive.',
        'Verify HTTPS security and official privacy/terms disclosures.',
      ],
      icon: Icons.account_balance_rounded,
    ),
    ReferenceGuide(
      id: 'ref_reliability_rubric',
      category: 'Rubric',
      title: '5-Step Source Reliability Rubric',
      summary:
          'Evaluate any article, dataset, or briefing systematically before sharing or citing it.',
      checklist: [
        'Authority — Who published this and what expertise do they hold?',
        'Currency — When was it published or last revised?',
        'Evidence — Are primary records, data, or studies linked clearly?',
        'Neutrality — Does the tone inform calmly or push emotional urgency?',
        'Corroboration — Do at least two independent sources agree?',
      ],
      icon: Icons.fact_check_rounded,
    ),
    ReferenceGuide(
      id: 'ref_primary_secondary',
      category: 'Guide',
      title: 'Primary vs. Secondary Sources',
      summary:
          'Understand the difference between original evidence and interpreted commentary.',
      checklist: [
        'Primary: Official laws, census datasets, court filings, original research.',
        'Secondary: News summaries, explainer articles, policy analyses, reviews.',
        'Tip: Use secondary sources for overview, then verify key numbers in primary records.',
      ],
      icon: Icons.layers_rounded,
    ),
    ReferenceGuide(
      id: 'ref_open_data_glossary',
      category: 'Glossary',
      title: 'Open Data Literacy & Units',
      summary:
          'Essential terms to avoid misreading public charts, averages, and statistical reports.',
      checklist: [
        'Per Capita — Adjusted per population unit so different regions compare fairly.',
        'Median vs. Mean — Median resists distortion from extreme outliers.',
        'Margin of Error — Indicates the expected uncertainty range of a survey estimate.',
        'Y-Axis Scale — Always check whether a chart starts at zero or truncates values.',
      ],
      icon: Icons.analytics_rounded,
    ),
  ];
}
