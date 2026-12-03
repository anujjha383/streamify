import 'package:flutter/material.dart';

/// Mutable color tokens. ThemeService flips these between the dark and
/// light palettes and calls notifyListeners(); every screen reads these
/// statics on each rebuild, so no screen needs to know about theming itself.
class AppColors {
  static Color background = _dark.background;
  static Color surface = _dark.surface;
  static Color surfaceLight = _dark.surfaceLight;
  static Color card = _dark.card;
  static const accent = Color(0xFF1DB954);
  static Color textSecondary = _dark.textSecondary;
  static Color textPrimary = _dark.textPrimary;
  static Color iconOnAccent = _dark.iconOnAccent;

  static void applyDark() {
    background = _dark.background;
    surface = _dark.surface;
    surfaceLight = _dark.surfaceLight;
    card = _dark.card;
    textSecondary = _dark.textSecondary;
    textPrimary = _dark.textPrimary;
    iconOnAccent = _dark.iconOnAccent;
  }

  static void applyLight() {
    background = _light.background;
    surface = _light.surface;
    surfaceLight = _light.surfaceLight;
    card = _light.card;
    textSecondary = _light.textSecondary;
    textPrimary = _light.textPrimary;
    iconOnAccent = _light.iconOnAccent;
  }

  static final _dark = _Palette(
    background: const Color(0xFF000000),
    surface: const Color(0xFF121212),
    surfaceLight: const Color(0xFF1E1E1E),
    card: const Color(0xFF181818),
    textSecondary: const Color(0xFFB3B3B3),
    textPrimary: Colors.white,
    iconOnAccent: Colors.black,
  );

  static final _light = _Palette(
    background: const Color(0xFFFFFFFF),
    surface: const Color(0xFFF5F5F5),
    surfaceLight: const Color(0xFFECECEC),
    card: const Color(0xFFF0F0F0),
    textSecondary: const Color(0xFF5E5E5E),
    textPrimary: Colors.black,
    iconOnAccent: Colors.white,
  );
}

class _Palette {
  final Color background;
  final Color surface;
  final Color surfaceLight;
  final Color card;
  final Color textSecondary;
  final Color textPrimary;
  final Color iconOnAccent;
  _Palette({
    required this.background,
    required this.surface,
    required this.surfaceLight,
    required this.card,
    required this.textSecondary,
    required this.textPrimary,
    required this.iconOnAccent,
  });
}

class AppThemes {
  static ThemeData get dark => _build(Brightness.dark);
  static ThemeData get light => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? AppColors._dark.background : AppColors._light.background;
    final surface = isDark ? AppColors._dark.surface : AppColors._light.surface;
    final textSecondary =
        isDark ? AppColors._dark.textSecondary : AppColors._light.textSecondary;
    final textPrimary =
        isDark ? AppColors._dark.textPrimary : AppColors._light.textPrimary;

    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      primaryColor: AppColors.accent,
      colorScheme: isDark
          ? const ColorScheme.dark(
              primary: AppColors.accent,
              secondary: AppColors.accent,
              surface: Color(0xFF121212),
            )
          : ColorScheme.light(
              primary: AppColors.accent,
              secondary: AppColors.accent,
              surface: surface,
            ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: textPrimary,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: textPrimary,
        inactiveTrackColor: textPrimary.withOpacity(0.24),
        thumbColor: textPrimary,
        trackHeight: 3,
        overlayShape: SliderComponentShape.noOverlay,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
      textTheme: TextTheme(
        bodyMedium: TextStyle(color: textPrimary),
        bodyLarge: TextStyle(color: textPrimary),
      ),
      useMaterial3: true,
    );
  }
}
