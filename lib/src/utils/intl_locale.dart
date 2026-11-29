import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat, Intl, NumberFormat;

/// The locale intl falls back to: its symbols are always there.
const _fallback = 'en_US';

/// The intl locale name to format in for [locale], as [exists] knows
/// locales: [locale]'s canonical name (`de_CH`) if [exists] knows it, else
/// its language (`de`) if [exists] knows that, else American English. A
/// date or number written in English is better than an exception.
///
/// Never throws: intl's `DateFormat.localeExists` throws, rather than
/// answering, while no date symbols are loaded, which counts as not known.
@internal
String resolveIntlLocale(
  Locale? locale, {
  required bool Function(String name) exists,
}) {
  if (locale == null) return _fallback;
  bool known(String name) {
    try {
      return exists(name);
    } on Object {
      return false;
    }
  }

  final String tag;
  try {
    tag = Intl.canonicalizedLocale(locale.toLanguageTag());
  } on Object {
    return _fallback;
  }
  if (known(tag)) return tag;
  final language = locale.languageCode;
  if (known(language)) return language;
  return _fallback;
}

/// The intl locale to format dates in for [locale]; see
/// [resolveIntlLocale].
@internal
String intlDateLocale(Locale? locale) =>
    resolveIntlLocale(locale, exists: DateFormat.localeExists);

/// The intl locale to format numbers in for [locale]; see
/// [resolveIntlLocale].
@internal
String intlNumberLocale(Locale? locale) =>
    resolveIntlLocale(locale, exists: NumberFormat.localeExists);

/// The intl locale to format dates in at [context]: the app's locale, as
/// [resolveIntlLocale] finds it.
@internal
String intlDateLocaleOf(BuildContext context) =>
    intlDateLocale(Localizations.maybeLocaleOf(context));

/// The intl locale to format numbers in at [context]: the app's locale, as
/// [resolveIntlLocale] finds it.
@internal
String intlNumberLocaleOf(BuildContext context) =>
    intlNumberLocale(Localizations.maybeLocaleOf(context));
