# sourceva

**Find. Verify. Understand.**

Sourceva is an offline-first Android mobile application built with **Flutter + Dart** and **SQLite** that helps users discover public information sources, learn how to evaluate source reliability, understand government portals and procedures, and test their knowledge through interactive quizzes.

---

## Application Details

| Field | Value |
|---|---|
| **Application Name** | SOURCEVA |
| **Application ID (Package Name)** | `com.sourceva.app` |
| **Platform** | Android |
| **Technology Stack** | Flutter, Dart, Material Design 3 |
| **Local Storage** | SQLite (`sourceva.db`) + Local JSON Assets |
| **Release APK** | [`apk/sourceva-1.0.0.apk`](apk/sourceva-1.0.0.apk) (48.0 MB) |

---

## End User

Sourceva is designed for everyday Android users who need clear, beginner-friendly guidance on finding and checking public information, including:

- **Students and learners** researching public records, government data, and academic references.
- **Citizens and first-time portal users** navigating official government websites, public services, eligibility notes, and application procedures.
- **General smartphone users** who want to recognize misinformation, rumors, and look-alike websites before trusting or sharing forwarded messages.
- **Educators and community volunteers** teaching basic digital and media literacy completely offline.

No account or mandatory registration is required.

---

## Workflow

```mermaid
flowchart TD
    A["Splash Screen<br/>(Logo, SOURCEVA, Tagline)"] --> B{"Onboarding Completed?"}
    B -- "No (First Launch)" --> C["3-Page Onboarding<br/>(Skip / Next / Get Started)"]
    C --> D["Save Status in SQLite"]
    D --> E["Main Shell (5 Bottom Tabs)"]
    B -- "Yes" --> E

    E --> F["Home Dashboard<br/>Welcome, Search, Progress, Shortcuts, Categories, Tips"]
    E --> G["Learn<br/>8 Categories & Topic Details"]
    E --> H["Quiz<br/>32 Local JSON Questions & Results"]
    E --> I["References<br/>Guides, Definitions, Official Links, FAQs"]
    E --> J["Profile<br/>Name, Stats, Bookmarks, History, Settings"]

    G --> K["Topic Details<br/>Read, Bookmark, Mark Complete, Prev/Next"]
    I --> L["Source Verification Guide<br/>Interactive 7-Step Checklist"]
    I --> M["Public Info & Govt Info Guides"]
    H --> N["Quiz Results & Saved Attempt History"]
    F --> O["Global Offline Search"]
```

1. **Launch & Onboarding:** The animated splash screen checks SQLite for onboarding status. First-time users view a 3-step introduction (*Public Information Sources*, *Source Reliability*, and *Knowledge Testing*) with Skip, Next, and Get Started controls; returning users go directly to the dashboard.
2. **Discover & Learn:** From **Home** or **Learn**, users open any of the 8 learning categories to read plain-language explanations, examples, step-by-step guidance, and key takeaways, bookmark topics, and mark progress complete.
3. **Verify Manually:** Users practice evaluating sources through the **Public Information Source Guide**, the **Government Information Guide**, and the interactive **7-Step Source Verification Checklist** (saved locally; provides educational guidance rather than automatic live website verification).
4. **Test Knowledge:** In **Quiz**, users take randomized quizzes (Quick Mixed 10, Full Practice 32, or per-category), receive instant answer feedback and explanations, and review final results while attempts and average scores persist locally.
5. **Reference, Search & Manage:** Users search offline across topics, guides, definitions, official portals, and FAQs, bookmark both topics and references, open verified official links when connected to the internet, and manage their profile, theme, and saved progress anytime.

---

## Features

- **Professional Material Design 3 UI:** Dark green (`#1B4332`), white (`#FFFFFF`), and light green (`#D8F3DC`) palette with light/dark theme toggle, rounded cards, responsive layouts (compact phones through tablets), and smooth animations.
- **Animated Splash & 3-Page Onboarding:** Custom vector Sourceva logo, wordmark (`SOURCEVA`), tagline (`Find. Verify. Understand.`), page indicators, and locally saved onboarding state.
- **Home Dashboard & 5-Tab Navigation:** Persistent `Home`, `Learn`, `Quiz`, `References`, and `Profile` bottom navigation with welcome message, global search trigger, live learning progress card, Quiz and Reference shortcuts, 8 category tiles, featured topics, and rotating daily tips.
- **8 Structured Learning Categories & Detailed Topic Pages:**
  1. Introduction to Public Information Sources
  2. Official Government Websites
  3. Government Departments and Portals
  4. Public Service Information
  5. Identifying Reliable Information
  6. Fake Information and Misinformation
  7. Verifying Information Sources
  8. Understanding Government Procedures

  Each topic includes a simple explanation, important points, realistic examples, step-by-step guidance, key takeaways, bookmarking, completion tracking, and Previous/Next navigation.
- **Dedicated Guides & Interactive Checklist:**
  - **Public Information Source Guide** (types, official vs. unofficial sources, government websites, public service portals, and examples)
  - **Source Verification Guide & 7-Step Interactive Checklist** (domain, publisher, date, official references, contact details, suspicious sites, cross-checking) with saved progress and a clear educational-guidance disclaimer
  - **Government Information Guide** (departments, portals, public services, application procedures, eligibility, required documents, and status tracking with illustrative examples and official links)
- **Interactive Quiz System (32 Local Questions):** Stored offline in `assets/data/quiz_questions.json` (4 questions per category, 4 options each, single correct answer, explanation). Supports randomized sessions, Submit Answer feedback, detailed results (total, correct, incorrect, score, percentage, performance message), Retake, Return to Home, and saved attempt history with accurate average score calculation.
- **Reference Materials & Verified Official Links:** Definitions and government terminology, expandable FAQs, and clickable official portals (`india.gov.in`, `data.gov.in`, `pib.gov.in`, `usa.gov`, `gov.uk`) showing responsible organizations. Checks connectivity before opening external links.
- **Live Offline Global Search:** Searches locally across learning topics, guides, definitions, official portals, and FAQs with instant filtering, a clear button, and a no-results state.
- **Full Bookmark System:** Add, remove, filter, and manage bookmarks for both **learning topics** and **references** (official links and definitions), synced between screens and the **Profile** tab.
- **User Profile (No Registration Required):** Editable local display name, total quizzes completed, average quiz score, learning progress bar, bookmarked topics, saved references, completed topics, recent quiz attempts, dark/light theme toggle, replay onboarding, and reset progress with confirmation.
- **Offline-First SQLite Persistence:** Stores user profile, onboarding status, topic completion, topic bookmarks, reference bookmarks, verification checklist state, and quiz attempts locally in `sourceva.db` — core features work completely without internet access.

---

## Disclaimer

Sourceva provides educational guidance, verification checklists, and links to established official portals. It does **not** perform live automated verification or government certification of arbitrary websites. Always confirm current legal rules, fees, deadlines, and document lists directly on the responsible official government portal.

---

## Installation & Rebuilding

### Install on Android
1. Download [`apk/sourceva-1.0.0.apk`](apk/sourceva-1.0.0.apk) to your Android phone.
2. Open the APK from your device's **Files** app and allow **Install unknown apps** if prompted.
3. Tap **Install** and open **SOURCEVA**.

### Rebuild from Source
```powershell
cd sourceva
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
The rebuilt APK will be generated at `sourceva/build/app/outputs/flutter-apk/app-release.apk`.
