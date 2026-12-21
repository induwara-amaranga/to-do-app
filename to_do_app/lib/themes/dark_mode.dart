import 'package:flutter/material.dart';
import 'package:to_do_app/themes/app_colors.dart';
import 'package:to_do_app/themes/dark_controls.dart';

/// Material controls are coloured from the accent ([withDarkControls]):
/// `primary` here is the near-black surface.
ThemeData darkMode = withDarkControls(
  ThemeData(
    colorScheme: ColorScheme.dark(
      primary: const Color.fromARGB(255, 20, 20, 20),
      // Grey text and icons on the dark surface: #7A7A7A was 4.3:1, below
      // the 4.5:1 text needs.
      onPrimary: const Color(0xFFA6A6A6),
      secondary: const Color.fromARGB(255, 30, 30, 30),
      tertiary: const Color.fromARGB(255, 47, 47, 47),
      inversePrimary: Colors.grey.shade300,
      //onSecondary: Colors.white,
      //background: Colors.grey.shade800,
      //onBackground: Colors.white,
      surface: const Color.fromARGB(255, 20, 20, 20),
      //onSurface: Colors.white,
    ),
    extensions: const [AppColors.dark],
  ),
  AppColors.dark,
);
