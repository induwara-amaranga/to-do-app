import 'package:flutter/widgets.dart';
import 'package:to_do_app/l10n/app_language.dart';
import 'package:to_do_app/l10n/l10n.dart';

/// The app's language (Settings › Language). [MaterialApp.locale] follows it.
class LanguageProvider extends ChangeNotifier {
  String _language;
  final void Function(String language) onChanged;

  LanguageProvider({required String initial, required this.onChanged})
    : _language = AppLanguage.normalize(initial) {
    AppStrings.use(locale);
  }

  String get language => _language;
  Locale get locale => AppLanguage.localeOf(_language);

  void set(String language) {
    final next = AppLanguage.normalize(language);
    if (next == _language) return;
    _language = next;
    AppStrings.use(locale);
    onChanged(next);
    notifyListeners();
  }
}
