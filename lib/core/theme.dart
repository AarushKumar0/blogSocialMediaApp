import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


ThemeData buildTheme() {
  final base = ThemeData(
    colorSchemeSeed: const Color(0xFF4F46E5),
    useMaterial3: true,
    brightness: Brightness.light,
  );
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme),
    appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      showSelectedLabels: true,
      showUnselectedLabels: false,
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    cardTheme: const CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
    ),
  );
}


