import 'package:flutter/widgets.dart';
import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

extension YawmyLocalization on BuildContext {
  AppLocalizations get yawmy =>
      AppLocalizations.of(this) ??
      lookupAppLocalizations(Localizations.localeOf(this));
}
