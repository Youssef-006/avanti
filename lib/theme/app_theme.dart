import 'package:material_ui/material_ui.dart';

abstract final class AvantiColors {
  static const orange = Color(0xFFFC5200);
  static const orangeText = Color(0xFFAB3900);
  static const white = Color(0xFFFFFFFF);
  static const surface = Color(0xFFF6F6F6);
  static const ink = Color(0xFF171717);
  static const muted = Color(0xFF737373);
  static const line = Color(0xFFE8E8E8);
}

const pagePadding = EdgeInsets.symmetric(horizontal: 20);

ThemeData avantiTheme() {
  final colors =
      ColorScheme.fromSeed(
        seedColor: AvantiColors.orange,
        brightness: Brightness.light,
      ).copyWith(
        primary: AvantiColors.orangeText,
        surface: AvantiColors.white,
        onSurface: AvantiColors.ink,
        onSurfaceVariant: AvantiColors.muted,
        outlineVariant: AvantiColors.line,
      );

  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: AvantiColors.line),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: AvantiColors.white,
    dividerTheme: const DividerThemeData(color: AvantiColors.line, space: 1),
    appBarTheme: const AppBarTheme(
      backgroundColor: AvantiColors.white,
      foregroundColor: AvantiColors.ink,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: AvantiColors.ink,
        fontSize: 19,
        fontWeight: FontWeight.w700,
      ),
      centerTitle: false,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 38,
        height: 1.08,
        letterSpacing: -1.6,
        fontWeight: FontWeight.w800,
      ),
      headlineMedium: TextStyle(
        fontSize: 30,
        height: 1.15,
        letterSpacing: -0.9,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: TextStyle(
        fontSize: 21,
        letterSpacing: -0.45,
        fontWeight: FontWeight.w800,
      ),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(fontSize: 16, height: 1.4),
      bodyMedium: TextStyle(fontSize: 14, height: 1.4),
      labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AvantiColors.surface,
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: const BorderSide(
          color: AvantiColors.orangeText,
          width: 1.5,
        ),
      ),
      errorMaxLines: 3,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AvantiColors.orange,
        foregroundColor: AvantiColors.ink,
        minimumSize: const Size(0, 52),
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 52),
        side: const BorderSide(color: AvantiColors.line),
        shape: shape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AvantiColors.orangeText,
        minimumSize: const Size(48, 48),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dialogTheme: DialogThemeData(
      shape: shape,
      backgroundColor: AvantiColors.white,
    ),
  );
}
