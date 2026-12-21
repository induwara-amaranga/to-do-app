import 'package:flutter/widgets.dart';

/// The app's languages. Settings store the English name ([AppSettings.language]);
/// a name from an older version that is no longer offered falls back to English.
class AppLanguage {
  static const english = 'English';
  static const sinhala = 'Sinhala';
  static const tamil = 'Tamil';
  static const spanish = 'Spanish';
  static const japanese = 'Japanese';
  static const chinese = 'Chinese';
  static const hindi = 'Hindi';

  static const all = [english, sinhala, tamil, spanish, japanese, chinese, hindi];

  static Locale localeOf(String name) => switch (name) {
    sinhala => const Locale('si'),
    tamil => const Locale('ta'),
    spanish => const Locale('es'),
    japanese => const Locale('ja'),
    // Simplified Chinese.
    chinese => const Locale('zh'),
    hindi => const Locale('hi'),
    _ => const Locale('en'),
  };

  /// The language's name in that language, for the picker.
  static String nativeName(String name) => switch (name) {
    sinhala => 'සිංහල',
    tamil => 'தமிழ்',
    spanish => 'Español',
    japanese => '日本語',
    chinese => '简体中文',
    hindi => 'हिन्दी',
    _ => 'English',
  };

  /// [name] if it is offered, else English.
  static String normalize(String name) => all.contains(name) ? name : english;
}
