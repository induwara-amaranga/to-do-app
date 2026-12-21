import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/themes/app_colors.dart';
import 'package:to_do_app/themes/app_theme.dart';
import 'package:to_do_app/themes/dark_controls.dart';
import 'package:to_do_app/themes/dark_mode.dart';

void main() {
  group('dark theme contrast', () {
    test('every accent choice reads as text on the dark background', () {
      for (final accent in kAccentChoices) {
        final colors =
            buildAppTheme(dark: true, accent: accent).extension<AppColors>()!;
        expect(
          contrastRatio(colors.accent, kDarkSurface),
          greaterThanOrEqualTo(4.5),
          reason: 'accent $accent',
        );
        // Content on the accent (FABs, filled buttons) stays readable too.
        expect(
          contrastRatio(colors.onAccent, colors.accent),
          greaterThanOrEqualTo(4.5),
          reason: 'on accent $accent',
        );
      }
    });

    test('an accent that already reads is not changed, others keep their hue', () {
      expect(readableOnDark(kAccent), kAccent);
      const pink = Color(0xFFBE185D);
      final lighter = readableOnDark(pink);
      expect(lighter, isNot(pink));
      expect(
        HSLColor.fromColor(lighter).hue,
        closeTo(HSLColor.fromColor(pink).hue, 1),
      );
    });

    test('greys used for text and borders are readable', () {
      final dark = AppColors.dark;
      expect(contrastRatio(dark.muted, kDarkSurface), greaterThanOrEqualTo(4.5));
      expect(
        contrastRatio(darkMode.colorScheme.onPrimary, kDarkSurface),
        greaterThanOrEqualTo(4.5),
      );
      expect(contrastRatio(dark.outline, kDarkSurface), greaterThanOrEqualTo(1.8));
    });

    test('Material controls take the accent, not the near-black primary', () {
      const pink = Color(0xFFBE185D);
      for (final theme in [darkMode, buildAppTheme(dark: true, accent: pink)]) {
        final accent = theme.extension<AppColors>()!.accent;
        expect(
          theme.checkboxTheme.fillColor!.resolve({WidgetState.selected}),
          accent,
        );
        expect(
          theme.filledButtonTheme.style!.backgroundColor!.resolve({}),
          accent,
        );
        expect(
          theme.textButtonTheme.style!.foregroundColor!.resolve({}),
          accent,
        );
        expect(theme.textSelectionTheme.cursorColor, accent);
        expect(theme.progressIndicatorTheme.color, accent);
        expect(
          contrastRatio(
            theme.snackBarTheme.actionTextColor!,
            theme.snackBarTheme.backgroundColor!,
          ),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  });
}
