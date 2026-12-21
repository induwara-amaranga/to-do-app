import 'package:flutter/material.dart';
import 'package:to_do_app/themes/app_colors.dart';

/// The dark theme's background (also its Material `primary`).
const Color kDarkSurface = Color(0xFF141414);

const Color _snackBackground = Color(0xFF2E2E2E);

/// Contrast ratio between two colours (WCAG).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// [accent] made light enough to read as text on the dark background
/// (at least 4.5:1), keeping its hue. Deep accents (pink, teal, blue,
/// purple, red) were about 2.5-3:1 there; the default amber is unchanged.
Color readableOnDark(
  Color accent, {
  Color background = kDarkSurface,
  double minContrast = 4.5,
}) {
  if (contrastRatio(accent, background) >= minContrast) return accent;
  var hsl = HSLColor.fromColor(accent);
  while (hsl.lightness < 0.95 &&
      contrastRatio(hsl.toColor(), background) < minContrast) {
    hsl = hsl.withLightness((hsl.lightness + 0.02).clamp(0.0, 1.0));
  }
  return hsl.toColor();
}

/// The dark theme's Material `primary` is a near-black surface (app bars use
/// it), so every Material control that colours itself from `primary`
/// (checkboxes, switches, radios, filled and text buttons, the text cursor,
/// focus lines, progress indicators, date and time pickers) came out
/// near-black with grey on it: hard to see, and looking disabled. These
/// component themes colour them from the accent instead.
ThemeData withDarkControls(ThemeData base, AppColors c) {
  final accent = c.accent, on = c.onAccent;
  final onSurface = base.colorScheme.onSurface;
  final disabledFill = onSurface.withValues(alpha: 0.12);
  final disabledText = onSurface.withValues(alpha: 0.38);

  Color? selectedOr(Set<WidgetState> s, Color selected, Color? other) {
    if (s.contains(WidgetState.disabled)) return disabledText;
    return s.contains(WidgetState.selected) ? selected : other;
  }

  final textButton = TextButton.styleFrom(
    foregroundColor: accent,
    disabledForegroundColor: disabledText,
  );

  return base.copyWith(
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => selectedOr(s, accent, Colors.transparent),
      ),
      checkColor: WidgetStatePropertyAll(on),
      side: BorderSide(color: c.muted, width: 2),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => selectedOr(s, accent, c.muted),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => selectedOr(s, on, c.muted),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => selectedOr(s, accent, c.trackOff),
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? accent : c.muted,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: on,
        disabledBackgroundColor: disabledFill,
        disabledForegroundColor: disabledText,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: c.accentSoft,
        foregroundColor: accent,
        disabledBackgroundColor: disabledFill,
        disabledForegroundColor: disabledText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: accent,
        disabledForegroundColor: disabledText,
        side: BorderSide(color: c.outline),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: textButton),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: accent,
      linearTrackColor: accent.withValues(alpha: 0.22),
      circularTrackColor: Colors.transparent,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: accent,
      selectionColor: accent.withValues(alpha: 0.35),
      selectionHandleColor: accent,
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: accent, width: 2),
      ),
      floatingLabelStyle: TextStyle(color: accent),
    ),
    tabBarTheme: TabBarThemeData(
      indicatorColor: accent,
      labelColor: onSurface,
      unselectedLabelColor: c.muted,
    ),
    // Material's dark snackbar is light grey, and its actions used
    // `inversePrimary` (light grey too): "Undo" and "Edit" were invisible.
    snackBarTheme: SnackBarThemeData(
      backgroundColor: _snackBackground,
      contentTextStyle: const TextStyle(color: Color(0xFFEDEDED), fontSize: 14),
      actionTextColor: readableOnDark(accent, background: _snackBackground),
      closeIconColor: const Color(0xFFEDEDED),
    ),
    datePickerTheme: DatePickerThemeData(
      headerForegroundColor: onSurface,
      dayForegroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? on : null,
      ),
      dayBackgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? accent : null,
      ),
      todayForegroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? on : accent,
      ),
      todayBackgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? accent : null,
      ),
      todayBorder: BorderSide(color: accent),
      yearForegroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? on : null,
      ),
      yearBackgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? accent : null,
      ),
      confirmButtonStyle: textButton,
      cancelButtonStyle: textButton,
    ),
    timePickerTheme: TimePickerThemeData(
      dialHandColor: accent,
      dialTextColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? on : onSurface,
      ),
      hourMinuteColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? c.accentSoft
            : onSurface.withValues(alpha: 0.08),
      ),
      hourMinuteTextColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? accent : onSurface,
      ),
      dayPeriodColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? c.accentSoft
            : Colors.transparent,
      ),
      dayPeriodTextColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? accent : c.muted,
      ),
      dayPeriodBorderSide: BorderSide(color: c.outline),
      entryModeIconColor: accent,
      confirmButtonStyle: textButton,
      cancelButtonStyle: textButton,
    ),
  );
}
