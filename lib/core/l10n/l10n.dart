import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medbat/core/l10n/arb/app_localizations.dart';

export 'package:medbat/core/l10n/arb/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Locales-independent access to the current localizations.
///
/// Blocs and other non-widget layers cannot reach a [BuildContext], so they
/// resolve the localizations from the locale that `MaterialApp` keeps in
/// [Intl.defaultLocale]. Falls back to English when no locale is available.
AppLocalizations get currentAppLocalizations {
  final localeName = Intl.defaultLocale;
  if (localeName == null || localeName.isEmpty) {
    return lookupAppLocalizations(const Locale('en'));
  }

  final languageCode = localeName.split(RegExp(r'[-_]')).first;
  final locale = AppLocalizations.supportedLocales.firstWhere(
    (supported) => supported.languageCode == languageCode,
    orElse: () => const Locale('en'),
  );
  return lookupAppLocalizations(locale);
}
