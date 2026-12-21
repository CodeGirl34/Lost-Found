import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static const Color paper = Color(0xFFF7F1E5);
  static const Color cork = Color(0xFFE9D8B8);
  static const Color ink = Color(0xFF1E2A44);
  static const Color inkSoft = Color(0xFF5B6680);
  static const Color lost = Color(0xFFFF5A5F);
  static const Color found = Color(0xFF12B886);
  static const Color sunny = Color(0xFFFFD43B);
  static const Color sky = Color(0xFF4DABF7);
  static const Color lilac = Color(0xFFB197FC);

  static Color typeColor(String type) => type == 'lost' ? lost : found;

  static Color noteTint(String type) =>
      type == 'lost' ? const Color(0xFFFFE3E3) : const Color(0xFFD3F9E8);

  static TextStyle marker(double size, {Color color = ink}) => TextStyle(
      fontFamily: 'PermanentMarker',
      fontSize: size,
      color: color,
      height: 1.1);

  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      colorScheme: ColorScheme.fromSeed(
        seedColor: ink,
        primary: ink,
        secondary: sunny,
        error: lost,
        surface: paper,
      ),
      scaffoldBackgroundColor: paper,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),

      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: SharedAxisPageTransitionsBuilder(
            transitionType: SharedAxisTransitionType.horizontal),
        TargetPlatform.iOS: SharedAxisPageTransitionsBuilder(
            transitionType: SharedAxisTransitionType.horizontal),
      }),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: ink,
        titleTextStyle: marker(24),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(color: inkSoft),
        hintStyle: TextStyle(color: inkSoft.withValues(alpha: 0.6)),
        prefixIconColor: inkSoft,
        suffixIconColor: inkSoft,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ink, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ink, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: sky, width: 2.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: lost, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: lost, width: 2.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Poppins'),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          minimumSize: const Size(150, 54),
          elevation: 0,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle:
            const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

BoxDecoration stickerBox({
  Color color = Colors.white,
  double radius = 20,
  double shadow = 4,
  Color border = AppTheme.ink,
}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border, width: 2),
      boxShadow: [
        BoxShadow(color: border, offset: Offset(shadow, shadow)),
      ],
    );
