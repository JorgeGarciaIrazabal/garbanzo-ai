import 'package:flutter/widgets.dart';

import 'package:garbanzo_ai/l10n/gen/app_localizations.dart';

/// Resolves [AppLocalizations] from [BuildContext], falling back to English in
/// isolated test harnesses that mount a bare widget without localization
/// delegates.
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}
