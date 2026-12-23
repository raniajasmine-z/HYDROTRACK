import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const navy = Color(0xFF0B2A6F);
const pastel = Color(0xFF9FD3FF);
const paleBlue = Color(0xFFBFE3FF);
const background = Color(0xFFEAF6FF);

ThemeData appTheme() {
  final colors = ColorScheme.fromSeed(seedColor: navy).copyWith(
    primary: navy,
    onPrimary: Colors.white,
    secondaryContainer: paleBlue,
    onSecondaryContainer: navy,
    surface: background,
    onSurface: navy,
  );
  final base = ThemeData(colorScheme: colors);

  return base.copyWith(
    scaffoldBackgroundColor: background,
    textTheme: GoogleFonts.nunitoTextTheme(base.textTheme)
        .apply(bodyColor: navy, displayColor: navy),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: navy,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: paleBlue,
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: navy, size: 28)),
    ),
  );
}
