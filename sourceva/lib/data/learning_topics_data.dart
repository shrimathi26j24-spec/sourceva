import 'package:material_ui/material_ui.dart';

import '../models/learning_topic.dart';

/// Complete beginner-friendly curriculum covering all 8 Sourceva learning categories.
class LearningTopicsData {
  LearningTopicsData._();

  static const List<LearningTopic> topics = [
    LearningTopic(
      id: 'intro_public_info',
      order: 1,
      title: 'Introduction to Public Information Sources',
      shortTitle: 'Public Information',
      description:
          'Understand what public information is, where it comes from, and why checking the source matters.',
      simpleExplanation:
          'Public information sources are official records, notices, statistics, and guides created for everyone to read. They help citizens understand rules, services, safety updates, and community facts without relying on rumors.',
      importantPoints: [
        'Public information is published openly for citizens, students, and researchers.',
        'Official sources come directly from responsible public authorities or institutions.',
        'Unofficial sources may summarize official news—always trace important claims back to the original source.',
        'Accurate information helps you save time, avoid scams, and make confident decisions.',
      ],
      examples: [
        'A national citizen portal listing official departments and public services.',
        'An open government data platform publishing annual population or weather datasets.',
        'An official press release explaining a newly announced policy or deadline.',
      ],
      steps: [
        'Start by deciding what exact fact, rule, or service you need to check.',
        'Look for the original public authority responsible for that topic.',
        'Open the official document, notice, or portal directly rather than relying on screenshots.',
        'Save or bookmark trustworthy pages for future reference.',
      ],
      keyTakeaways: [
        'Always ask: Who originally published this information?',
        'Prefer direct official records over forwarded summaries.',
        'Public information is strongest when it is open, dated, and traceable.',
      ],
      durationMinutes: 4,
      level: 'Beginner',
      icon: Icons.public_rounded,
      isFeatured: true,
    ),
    LearningTopic(
      id: 'official_websites',
      order: 2,
      title: 'Official Government Websites',
      shortTitle: 'Official Websites',
      description:
          'Spot genuine government domains, read security cues, and avoid look-alike websites.',
      simpleExplanation:
          'Government websites use reserved domain endings and clear agency branding to show they are authentic. Checking the full web address before reading or entering details keeps you safe from copycat pages.',
      importantPoints: [
        'Look for official domain endings such as .gov, .gov.in, .nic.in, or .gov.uk.',
        'Check spelling carefully—look-alike sites often swap letters or add urgent words.',
        'HTTPS (padlock icon) encrypts your connection, but it does not prove a site is official on its own.',
        'Authentic portals list a clear agency name, privacy policy, and official contact details.',
      ],
      examples: [
        'India National Portal: www.india.gov.in (National Informatics Centre).',
        'Official US Government Guide: www.usa.gov (U.S. General Services Administration).',
        'Official UK Government Portal: www.gov.uk (Government Digital Service).',
      ],
      steps: [
        'Read the entire URL from right to left to inspect the true domain ending.',
        'Confirm the site uses HTTPS and shows no browser security warnings.',
        'Scroll to the footer to verify the owning ministry or agency and contact info.',
        'If unsure, navigate manually from a known national directory portal.',
      ],
      keyTakeaways: [
        'Inspect the exact domain name—never trust logos or colors alone.',
        'HTTPS means encrypted, not automatically government-verified.',
        'Bookmark official portals you visit regularly to avoid mistyped links.',
      ],
      durationMinutes: 5,
      level: 'Beginner',
      icon: Icons.language_rounded,
      isFeatured: true,
    ),
    LearningTopic(
      id: 'govt_departments',
      order: 3,
      title: 'Government Departments and Portals',
      shortTitle: 'Govt Departments',
      description:
          'Learn how ministries, local offices, press bureaus, and open data portals organize information.',
      simpleExplanation:
          'Governments divide responsibilities across specialized departments—such as education, health, transport, and finance. Knowing which department owns a topic helps you go straight to the right official portal.',
      importantPoints: [
        'National gateway portals link citizens to ministries, state agencies, and local offices.',
        'Press information bureaus issue official clarifications and policy announcements.',
        'Open data portals publish public datasets with methodology notes and dates.',
        'Rules and forms can differ between central, state, and local authorities.',
      ],
      examples: [
        'Press Information Bureau (pib.gov.in) for official government announcements in India.',
        'Open Government Data Platform (data.gov.in) for downloadable public datasets.',
        'A municipal portal handling local property records or community notices.',
      ],
      steps: [
        'Identify whether your question is national, state/regional, or local.',
        'Use an official national directory to locate the responsible ministry or agency.',
        'Check the department’s "Notices", "FAQ", or "Guidelines" section first.',
        'Verify publication dates to make sure the circular is still active.',
      ],
      keyTakeaways: [
        'Matching your question to the right department saves time.',
        'Always verify whether a rule applies nationally or only to your region.',
        'Use central directories whenever you do not know a department’s URL.',
      ],
      durationMinutes: 5,
      level: 'Beginner',
      icon: Icons.account_balance_rounded,
    ),
    LearningTopic(
      id: 'public_services',
      order: 4,
      title: 'Public Service Information',
      shortTitle: 'Public Services',
      description:
          'Navigate public service listings, eligibility notes, fee schedules, and safe online applications.',
      simpleExplanation:
          'Public service portals explain how citizens access official documents, registrations, renewals, and assistance programs. Reading the official page carefully helps you avoid unofficial middlemen and extra fees.',
      importantPoints: [
        'Check official eligibility criteria, deadlines, and fee tables before applying.',
        'Watch out for unofficial intermediary sites charging unnecessary "processing fees".',
        'Never share passwords, OTPs, or banking PINs with strangers offering shortcuts.',
        'Keep your official application reference number to track updates securely.',
      ],
      examples: [
        'Illustrative example: Checking an official portal to see whether a certificate renewal is free or has a standard published fee.',
        'Illustrative example: Saving a digital acknowledgment PDF after submitting a service request.',
        'Reading published helpline numbers directly on the issuing agency website.',
      ],
      steps: [
        'Open the official service description from a verified national or agency portal.',
        'Read eligibility rules, required documents, and published timelines.',
        'Prepare clear copies of required documents in accepted formats.',
        'Submit only through the official portal and save your acknowledgment number.',
      ],
      keyTakeaways: [
        'Verify official fees before making any payment online.',
        'Keep reference numbers and receipts safely for status tracking.',
        'Do not rely on forwarded messages for service deadlines.',
      ],
      durationMinutes: 6,
      level: 'Beginner',
      icon: Icons.support_agent_rounded,
    ),
    LearningTopic(
      id: 'reliable_info',
      order: 5,
      title: 'Identifying Reliable Information',
      shortTitle: 'Reliable Info',
      description:
          'Spot strong evidence, clear authorship, neutral tone, and up-to-date citations.',
      simpleExplanation:
          'Reliable information is transparent about who wrote it, when it was published, and what evidence supports it. Checking a few core signals quickly separates solid reporting from weak or biased content.',
      importantPoints: [
        'Clear authorship: dependable sources name the author, team, or organization.',
        'Timeliness: verify both publication date and last-updated date.',
        'Evidence: reliable claims link to primary documents, data, or official statements.',
        'Neutral tone: informative content explains calmly without fear-mongering.',
      ],
      examples: [
        'A report that cites a published official dataset along with its year and limitations.',
        'An explainer article that quotes the full text of an official notice instead of a single line.',
        'A health update published by an accountable public institution with review dates.',
      ],
      steps: [
        'Check who wrote or published the content and why they are qualified.',
        'Read the publication date to confirm the facts are still current.',
        'Click linked references to inspect the underlying evidence.',
        'Evaluate whether the language informs fairly or tries to provoke anger/urgency.',
      ],
      keyTakeaways: [
        'Transparency about sources and dates builds trust.',
        'Calm, evidence-based explanations are more dependable than dramatic headlines.',
        'Always distinguish verified facts from personal opinion.',
      ],
      durationMinutes: 5,
      level: 'Beginner',
      icon: Icons.verified_rounded,
      isFeatured: true,
    ),
    LearningTopic(
      id: 'misinformation',
      order: 6,
      title: 'Fake Information and Misinformation',
      shortTitle: 'Misinformation',
      description:
          'Recognize rumors, misleading captions, manipulated screenshots, and urgent share traps.',
      simpleExplanation:
          'False information spreads rapidly when emotions run high. Knowing the difference between honest mistakes (misinformation) and deliberate deception (disinformation) helps you pause before trusting or sharing.',
      importantPoints: [
        'Misinformation is false info shared accidentally without intent to harm.',
        'Disinformation is created deliberately to mislead, trick, or manipulate people.',
        'Even real photos and videos can mislead when shared with the wrong date or location.',
        'High likes, views, or forwards never prove that a claim is accurate.',
      ],
      examples: [
        'A forwarded message saying "Send to 10 people immediately before this link disappears!"',
        'An old photograph reused with a new caption claiming a current emergency.',
        'An edited screenshot of a news headline with no working link to the original article.',
      ],
      steps: [
        'Pause when a message triggers strong fear, anger, or excitement.',
        'Look for classic red flags: typos, missing dates, no source link, or urgent share pressure.',
        'Search the headline or claim using independent trusted news or official portals.',
        'Choose not to forward anything you cannot verify.',
      ],
      keyTakeaways: [
        'Pause first, share only after verifying.',
        'Popularity on social media is not proof of truth.',
        'Real images can still carry false captions.',
      ],
      durationMinutes: 6,
      level: 'Beginner',
      icon: Icons.report_problem_rounded,
    ),
    LearningTopic(
      id: 'source_verification',
      order: 7,
      title: 'Verifying Information Sources',
      shortTitle: 'Source Verification',
      description:
          'Practice a practical 7-step verification habit including lateral reading and cross-checking.',
      simpleExplanation:
          'Source verification is the habit of checking claims from outside the webpage itself. By comparing independent sources and tracing the original publisher, you can judge credibility clearly and accurately.',
      importantPoints: [
        'Use lateral reading: open a new tab to check what independent sources say about the site.',
        'Verify facts against at least two independent, reputable sources.',
        'Check contact details, publisher ownership, and official disclaimers.',
        'Educational checklists guide your thinking—they do not perform live government certification.',
      ],
      examples: [
        'Leaving an unfamiliar blog to search its organization name and past reliability.',
        'Checking a viral policy claim directly on the official ministry press release page.',
        'Inspecting whether three different websites are all just copying the same unverified post.',
      ],
      steps: [
        'Check the website domain and URL spelling.',
        'Identify the original publisher and author.',
        'Check the publication or update date.',
        'Verify claims with official portals and compare independent sources.',
        'Inspect contact details and watch for suspicious pop-ups or fees.',
      ],
      keyTakeaways: [
        'Verify a website by looking outward, not only reading its own "About" promises.',
        'Multiple sites repeating one rumor does not count as independent confirmation.',
        'Use Sourceva’s interactive verification checklist to practice every step.',
      ],
      durationMinutes: 7,
      level: 'Intermediate',
      icon: Icons.fact_check_rounded,
      isFeatured: true,
    ),
    LearningTopic(
      id: 'govt_procedures',
      order: 8,
      title: 'Understanding Government Procedures',
      shortTitle: 'Govt Procedures',
      description:
          'Follow typical public application workflows, eligibility rules, document checks, and tracking.',
      simpleExplanation:
          'Most public procedures follow a predictable flow: learn the rules, confirm eligibility, gather documents, submit through the official portal, and track status. Understanding this flow reduces confusion and delays.',
      importantPoints: [
        'Always verify current requirements on the official department website—rules change over time.',
        'Eligibility criteria describe who qualifies (age, residency, role, or prior registration).',
        'Document format matters: blurry scans or missing signatures commonly cause delays.',
        'Application status should only be checked via the official tracker with your reference number.',
      ],
      examples: [
        'Illustrative example: Reading a portal’s official PDF guide before filling out a form.',
        'Illustrative example: Checking file-size and format limits (such as PDF/JPG) before uploading.',
        'Illustrative example: Using an official portal’s "Track Status" page instead of an SMS link.',
      ],
      steps: [
        'Find the official department page explaining the procedure.',
        'Confirm you meet every listed eligibility condition.',
        'Collect and double-check all required documents and acceptable formats.',
        'Complete the official application carefully and save the confirmation receipt.',
        'Track progress only through the official portal until completed.',
      ],
      keyTakeaways: [
        'Never rely on outdated screenshots or guessed document lists.',
        'Examples teach the workflow—always follow the official agency’s live instructions.',
        'Save every confirmation receipt and reference ID.',
      ],
      durationMinutes: 6,
      level: 'Intermediate',
      icon: Icons.assignment_turned_in_rounded,
    ),
  ];

  static LearningTopic? findById(String id) {
    for (final LearningTopic topic in topics) {
      if (topic.id == id) {
        return topic;
      }
    }
    return null;
  }

  static List<LearningTopic> get featuredTopics =>
      topics.where((LearningTopic t) => t.isFeatured).toList();
}
