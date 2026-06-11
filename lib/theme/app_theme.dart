import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF003087);
  static const primaryDark = Color(0xFF001A4E);
  static const primaryLight = Color(0xFF0052CC);

  static const lightBg = Color(0xFFF4F6FB);
  static const darkBg = Color(0xFF0D1117);
  static const darkCard = Color(0xFF161B22);
  static const darkSurface = Color(0xFF1C2330);
  static const darkBorder = Color(0xFF30363D);
}

class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: isDark ? AppColors.primaryLight : AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.primaryLight,
      onSecondary: Colors.white,
      error: Colors.red.shade700,
      onError: Colors.white,
      surface: isDark ? AppColors.darkCard : Colors.white,
      onSurface: isDark ? Colors.white : const Color(0xFF1A1A2E),
      onSurfaceVariant: isDark ? Colors.white70 : Colors.grey.shade700,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      cardColor: isDark ? AppColors.darkCard : Colors.white,
      dividerColor: isDark ? AppColors.darkBorder : Colors.grey.shade200,
      iconTheme: IconThemeData(color: isDark ? Colors.white70 : AppColors.primary),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: Colors.white,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white60,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? AppColors.primaryLight : AppColors.primary,
        foregroundColor: Colors.white,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.grey.shade100,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          fontSize: 12,
          color: isDark ? Colors.white : Colors.black87,
        ),
        secondaryLabelStyle: const TextStyle(color: Colors.white, fontSize: 12),
        checkmarkColor: Colors.white,
        side: BorderSide(color: isDark ? AppColors.darkBorder : Colors.grey.shade300),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? AppColors.primaryLight : AppColors.primary;
          }
          return isDark ? Colors.white54 : Colors.grey;
        }),
      ),
      listTileTheme: ListTileThemeData(
        tileColor: isDark ? AppColors.darkCard : Colors.white,
        iconColor: isDark ? AppColors.primaryLight : AppColors.primary,
        textColor: scheme.onSurface,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? AppColors.primaryLight : AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? AppColors.primaryLight : AppColors.primary,
          side: BorderSide(color: isDark ? AppColors.primaryLight : AppColors.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkSurface : Colors.white,
        labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.grey.shade700),
        hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: isDark ? AppColors.darkBorder : Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: isDark ? AppColors.darkBorder : Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? AppColors.primaryLight : AppColors.primary,
            width: 2,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppColors.darkCard : Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: isDark ? AppColors.primaryLight : AppColors.primary,
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? AppColors.darkBorder : Colors.grey.shade200,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: TextStyle(color: scheme.onSurface),
      ),
    );
  }

  static LinearGradient headerGradient(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [const Color(0xFF0A1628), AppColors.primary, AppColors.primaryLight]
          : [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
    );
  }
}

extension ThemeExtras on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get cardBg => Theme.of(this).cardColor;

  Color get surfaceBg => Theme.of(this).colorScheme.surface;

  Color get textPrimary => Theme.of(this).colorScheme.onSurface;

  Color get textSecondary => Theme.of(this).colorScheme.onSurfaceVariant;

  Color get borderColor => isDark ? AppColors.darkBorder : Colors.grey.shade300;

  Color get primaryColor => Theme.of(this).colorScheme.primary;

  Color get inputFill => Theme.of(this).inputDecorationTheme.fillColor ?? cardBg;

  Color get sectionTitleColor => textPrimary;
}
