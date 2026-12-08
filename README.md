# Yawmy | يومي

An Arabic-first, offline-first Flutter productivity application for everyday planning.

**Development status:** pre-release. See [open issues](https://github.com/mykholy/yawmy-flutter/issues) and [CI runs](https://github.com/mykholy/yawmy-flutter/actions) for verified progress.

## Current features
- Daily tasks, categories, priority, calendar selection, search and completion analytics.
- Deadline-based focus/break timer.
- Native transactional SQLite persistence with legacy data migration; web uses preferences.
- Egyptian Arabic interface, light/dark/system appearance, Alexandria and Manrope bundled fonts.
- Responsive layout and reduced-motion support.

## Run locally

Requires Flutter 3.29.3 and a supported Android toolchain for APK builds.

```bash
git clone https://github.com/mykholy/yawmy-flutter.git
cd yawmy-flutter
bash scripts/bootstrap.sh
flutter run
```

Bootstrap creates missing native runners and fetches pinned, OFL-licensed font assets. Fonts are bundled into the application.

## Quality

```bash
flutter analyze --fatal-infos --fatal-warnings
flutter test --coverage
flutter build web
flutter build apk --debug
```

CI builds Android and web and captures real browser screenshots. A successful debug build is not a signed production release. iOS, notification behavior, full English translation and physical-device QA remain release gates.

## Architecture
Feature-first modules with domain entities, repository contracts, data adapters, Riverpod controllers and Flutter presentation. See [architecture](docs/architecture.md), [design system](docs/design-system.md), [roadmap](docs/roadmap.md) and [visual QA](docs/visual-qa.md).

## License
Font assets are subject to their upstream OFL licenses. Application licensing is pending an explicit release decision.
