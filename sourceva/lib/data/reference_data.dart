import 'package:material_ui/material_ui.dart';

import '../models/learning_topic.dart';

/// Offline definitions, verified official portals, FAQs, and 7-step verification checklist.
class ReferenceData {
  ReferenceData._();

  static const List<VerificationStep> verificationChecklist = [
    VerificationStep(
      id: 'verify_domain',
      number: 1,
      title: 'Check the website domain',
      description:
          'Read the full web address carefully. Look for genuine domain endings (such as .gov, .gov.in, .nic.in, or .gov.uk) and check for misspellings.',
      tip: 'Be cautious of extra words like "free-benefits" or unrelated endings like ".xyz".',
      icon: Icons.language_rounded,
    ),
    VerificationStep(
      id: 'verify_publisher',
      number: 2,
      title: 'Identify the original publisher',
      description:
          'Find out which department, organization, or author created the content and whether they are accountable for the topic.',
      tip: 'Anonymous posts or pages without an About section need extra caution.',
      icon: Icons.person_search_rounded,
    ),
    VerificationStep(
      id: 'verify_date',
      number: 3,
      title: 'Check the publication date',
      description:
          'Confirm when the article, rule, or statistic was first published and when it was last updated.',
      tip: 'Accurate information from past years can still mislead if rules have changed.',
      icon: Icons.calendar_today_rounded,
    ),
    VerificationStep(
      id: 'verify_official',
      number: 4,
      title: 'Verify with official sources',
      description:
          'Cross-check important announcements, eligibility rules, and deadlines directly on the official department portal.',
      tip: 'Use a trusted national gateway portal if you do not know the department URL.',
      icon: Icons.account_balance_rounded,
    ),
    VerificationStep(
      id: 'verify_contact',
      number: 5,
      title: 'Look for contact information',
      description:
          'Legitimate organizations publish verifiable contact details, office addresses, official email domains, or helpline pages.',
      tip: 'Avoid portals that only provide personal chat handles or ask for private PINs.',
      icon: Icons.contact_mail_rounded,
    ),
    VerificationStep(
      id: 'verify_suspicious',
      number: 6,
      title: 'Identify suspicious websites',
      description:
          'Watch for aggressive pop-ups, broken links, urgent countdown timers, typos, or unusual "fast-track" payment requests.',
      tip: 'Close the page and check official fee tables independently before paying anything.',
      icon: Icons.shield_outlined,
    ),
    VerificationStep(
      id: 'verify_compare',
      number: 7,
      title: 'Compare multiple independent sources',
      description:
          'Check whether at least two independent, reputable sources report the same core facts and cite original records.',
      tip: 'Several sites copying the same rumor is not independent confirmation.',
      icon: Icons.compare_arrows_rounded,
    ),
  ];

  static const List<OfficialLink> officialLinks = [
    OfficialLink(
      id: 'link_india_gov',
      name: 'National Portal of India',
      organization: 'National Informatics Centre, Government of India',
      description:
          'Single-window gateway connecting citizens to central and state departments, services, and official directories.',
      url: 'https://www.india.gov.in',
      region: 'India',
    ),
    OfficialLink(
      id: 'link_data_gov_in',
      name: 'Open Government Data (OGD) Platform India',
      organization: 'National Informatics Centre, Ministry of Electronics & IT',
      description:
          'Official platform for downloadable public datasets, visualizations, and APIs across ministries.',
      url: 'https://data.gov.in',
      region: 'India',
    ),
    OfficialLink(
      id: 'link_pib',
      name: 'Press Information Bureau (PIB)',
      organization: 'Ministry of Information & Broadcasting, Government of India',
      description:
          'Official press releases, policy briefings, and verified public clarifications.',
      url: 'https://pib.gov.in',
      region: 'India',
    ),
    OfficialLink(
      id: 'link_usa_gov',
      name: 'USA.gov Official Guide',
      organization: 'U.S. General Services Administration',
      description:
          'Official guide to U.S. government information, agencies, benefits, and public services.',
      url: 'https://www.usa.gov',
      region: 'United States',
    ),
    OfficialLink(
      id: 'link_gov_uk',
      name: 'GOV.UK Official Portal',
      organization: 'Government Digital Service, UK Cabinet Office',
      description:
          'Official UK government portal for services, public records, guidance, and departments.',
      url: 'https://www.gov.uk',
      region: 'United Kingdom',
    ),
  ];

  static const List<DefinitionItem> definitions = [
    DefinitionItem(
      term: 'Public Information Source',
      category: 'Basics',
      definition:
          'Any record, notice, dataset, report, or portal made openly accessible to citizens by a public institution or responsible authority.',
    ),
    DefinitionItem(
      term: 'Primary Source',
      category: 'Verification',
      definition:
          'Original, first-hand evidence such as an official law, government circular, published dataset, or original research report.',
    ),
    DefinitionItem(
      term: 'Secondary Source',
      category: 'Verification',
      definition:
          'Content that summarizes, explains, or comments on primary sources—such as news explainers, guides, or review articles.',
    ),
    DefinitionItem(
      term: 'Official Domain',
      category: 'Web Safety',
      definition:
          'A reserved website ending (for example .gov, .gov.in, .nic.in, or .gov.uk) restricted to authorized government agencies.',
    ),
    DefinitionItem(
      term: 'Lateral Reading',
      category: 'Verification',
      definition:
          'Checking a source’s reliability by leaving the page briefly and searching what independent, trusted sources say about it.',
    ),
    DefinitionItem(
      term: 'Misinformation',
      category: 'Media Literacy',
      definition:
          'False or inaccurate information shared without deliberate intent to deceive (for example, forwarding an outdated rumor).',
    ),
    DefinitionItem(
      term: 'Disinformation',
      category: 'Media Literacy',
      definition:
          'False or manipulated information created and spread deliberately to mislead, scam, or influence people.',
    ),
    DefinitionItem(
      term: 'Open Data',
      category: 'Government',
      definition:
          'Non-personal public datasets published in reusable formats so citizens, journalists, and researchers can inspect and verify facts.',
    ),
    DefinitionItem(
      term: 'Eligibility Criteria',
      category: 'Procedures',
      definition:
          'The official conditions listed by an agency explaining who qualifies to apply for a specific public service or program.',
    ),
    DefinitionItem(
      term: 'Application Reference Number',
      category: 'Procedures',
      definition:
          'A unique acknowledgment ID issued when you submit a request, used to track processing status securely on the official portal.',
    ),
  ];

  static const List<FaqItem> faqs = [
    FaqItem(
      question: 'Does Sourceva automatically verify if a website is official?',
      answer:
          'No. Sourceva provides educational guidance, verification checklists, and curated links to well-known official portals. It does not perform live security or government certification checks on arbitrary URLs.',
    ),
    FaqItem(
      question: 'Do I need an internet connection to use Sourceva?',
      answer:
          'No. All 8 learning categories, guides, checklists, definitions, FAQs, and all 32 quiz questions work completely offline. Internet is only needed when you tap an external official government link.',
    ),
    FaqItem(
      question: 'Where is my learning progress and quiz history saved?',
      answer:
          'Your display name, completed topics, bookmarks, verification checklist ticks, and quiz attempts are stored locally on your Android device using SQLite. No account or registration is required.',
    ),
    FaqItem(
      question: 'Are government procedure examples official legal requirements?',
      answer:
          'No. Examples inside Sourceva illustrate typical workflows so beginners understand the steps. Actual fees, deadlines, and document lists vary by department and location—always confirm on the official portal.',
    ),
    FaqItem(
      question: 'How is my average quiz score calculated?',
      answer:
          'Your average quiz score is calculated as the mean percentage across every completed quiz attempt saved on your device.',
    ),
  ];
}
