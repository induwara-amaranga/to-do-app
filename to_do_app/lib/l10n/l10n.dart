import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:to_do_app/l10n/app_localizations.dart';

export 'package:to_do_app/l10n/app_localizations.dart';

final AppLocalizations _english = lookupAppLocalizations(const Locale('en'));

extension L10n on BuildContext {
  /// The app's strings in its current language. English where no
  /// localizations are set up (a page tested on its own).
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ?? _english;
}

/// The app's strings for code that has no [BuildContext]: notifications,
/// repeat-rule descriptions, sync messages, exports. Follows the language
/// chosen in Settings ([LanguageProvider] calls [use]).
class AppStrings {
  static AppLocalizations _current = _english;
  static Locale _locale = const Locale('en');

  static AppLocalizations get current => _current;
  static Locale get locale => _locale;

  /// Switches the strings and, when its date data is loaded
  /// (`initializeDateFormatting` in main), month and day names shown through
  /// `DateFormat` without an explicit locale. Stored dates never use this:
  /// DateTimeUtilsHelper pins their formats to English.
  static void use(Locale locale) {
    _locale = locale;
    _current = lookupAppLocalizations(locale);
    final tag = locale.toLanguageTag();
    bool loaded;
    try {
      loaded = DateFormat.localeExists(tag);
    } catch (_) {
      loaded = false; // no date data loaded at all (e.g. in tests)
    }
    Intl.defaultLocale = loaded ? tag : 'en_US';
  }
}
