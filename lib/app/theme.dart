import 'package:flutter/material.dart';

class QuizCampColors {
  static const ink = Color(0xFF172033);
  static const mutedInk = Color(0xFF4B5B73);
  static const canvas = Color(0xFFF4F7FB);
  static const canvasWarm = Color(0xFFFFF8EB);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFF8FAFC);
  static const line = Color(0xFFD5DEEA);
  static const focus = Color(0xFF0B5CAD);
  static const teal = Color(0xFF006C75);
  static const tealDark = Color(0xFF004C59);
  static const navy = Color(0xFF153E75);
  static const blue = Color(0xFF1F66D1);
  static const green = Color(0xFF157347);
  static const amber = Color(0xFFB35300);
  static const red = Color(0xFFC5281C);
  static const violet = Color(0xFF6F42C1);
}

ThemeData buildQuizCampTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: QuizCampColors.teal,
    brightness: Brightness.light,
    primary: QuizCampColors.teal,
    secondary: QuizCampColors.amber,
    surface: QuizCampColors.surface,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: QuizCampColors.canvas,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: QuizCampColors.ink,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: QuizCampColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w900,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: QuizCampColors.teal,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFCAD3DF),
        disabledForegroundColor: const Color(0xFF627086),
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: const BorderSide(color: QuizCampColors.line),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: QuizCampColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: QuizCampColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: QuizCampColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: QuizCampColors.focus, width: 2),
      ),
      labelStyle: const TextStyle(color: QuizCampColors.mutedInk),
      floatingLabelStyle: const TextStyle(
        color: QuizCampColors.focus,
        fontWeight: FontWeight.w700,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: QuizCampColors.teal,
        selectedForegroundColor: Colors.white,
        foregroundColor: QuizCampColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
      titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
      titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      bodyLarge: TextStyle(fontSize: 16, height: 1.35),
      bodyMedium: TextStyle(fontSize: 14, height: 1.35),
    ),
  );
}
