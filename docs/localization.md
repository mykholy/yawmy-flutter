# Localization

ARB files are the sole source of UI messages. Flutter gen-l10n generates typed AppLocalizations with semantic keys and integer placeholders. The BuildContext extension resolves the registered delegate; the locale lookup also permits isolated widget tests with Material localizations. Run flutter pub get and flutter gen-l10n before static analysis if generated files are missing. Do not edit generated files.
