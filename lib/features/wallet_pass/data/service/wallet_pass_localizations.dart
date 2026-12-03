import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:medbat/core/l10n/arb/app_localizations.dart';

Future<AppLocalizations> loadWalletPassLocalizations() {
  final locale = Intl.defaultLocale ?? 'en';
  final languageCode = locale.split(RegExp(r'[-_]')).first;
  return AppLocalizations.delegate.load(Locale(languageCode));
}
