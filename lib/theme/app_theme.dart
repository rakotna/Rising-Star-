import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

TextTheme _interTextTheme(TextTheme baseTheme) {
  return TextTheme(
    displayLarge: GoogleFonts.inter(textStyle: baseTheme.displayLarge),
    displayMedium: GoogleFonts.inter(textStyle: baseTheme.displayMedium),
    displaySmall: GoogleFonts.inter(textStyle: baseTheme.displaySmall),
    headlineLarge: GoogleFonts.inter(textStyle: baseTheme.headlineLarge),
    headlineMedium: GoogleFonts.inter(textStyle: baseTheme.headlineMedium),
    headlineSmall: GoogleFonts.inter(textStyle: baseTheme.headlineSmall),
    titleLarge: GoogleFonts.inter(textStyle: baseTheme.titleLarge),
    titleMedium: GoogleFonts.inter(textStyle: baseTheme.titleMedium),
    titleSmall: GoogleFonts.inter(textStyle: baseTheme.titleSmall),
    bodyLarge: GoogleFonts.inter(textStyle: baseTheme.bodyLarge),
    bodyMedium: GoogleFonts.inter(textStyle: baseTheme.bodyMedium),
    bodySmall: GoogleFonts.inter(textStyle: baseTheme.bodySmall),
    labelLarge: GoogleFonts.inter(textStyle: baseTheme.labelLarge),
    labelMedium: GoogleFonts.inter(textStyle: baseTheme.labelMedium),
    labelSmall: GoogleFonts.inter(textStyle: baseTheme.labelSmall),
  );
}

class AppColors {
  static const Color brandBlue = Color(0xFF1F4E8C);
  static const Color brandTeal = Color(0xFF19B5A5);
  static const Color brandBg = Color(0xFFF6F8FB);
  static const Color emergencyRed = Color(0xFFD93025);
  static const Color confirmGreen = Color(0xFF1E8E3E);

  // Light Material 3 Tokens
  static const Color lightPrimary = Color(0xFF1F4E8C);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFD6E3FF);
  static const Color lightOnPrimaryContainer = Color(0xFF001B3D);
  static const Color lightSecondary = Color(0xFF006A60);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFF74F8E6);
  static const Color lightOnSecondaryContainer = Color(0xFF00201C);
  static const Color lightTertiaryContainer = Color(0xFFFFDCC3);
  static const Color lightOnTertiaryContainer = Color(0xFF2F1500);
  static const Color lightError = Color(0xFFBB1713);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFFFDAD5);
  static const Color lightOnErrorContainer = Color(0xFF410001);
  static const Color lightSurface = Color(0xFFF6F8FB);
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFF2F4F7);
  static const Color lightSurfaceContainer = Color(0xFFECEEF1);
  static const Color lightSurfaceContainerHigh = Color(0xFFE6E8EB);
  static const Color lightOnSurface = Color(0xFF191C1E);
  static const Color lightOnSurfaceVariant = Color(0xFF434750);
  static const Color lightOutline = Color(0xFF737781);
  static const Color lightOutlineVariant = Color(0xFFC3C6D2);
  static const Color lightSuccess = Color(0xFF006E2A);
  static const Color lightSuccessContainer = Color(0xFF8FFA9B);
  static const Color lightOnSuccessContainer = Color(0xFF002108);

  // Dark Material 3 Tokens
  static const Color darkPrimary = Color(0xFFA9C7FF);
  static const Color darkOnPrimary = Color(0xFF003063);
  static const Color darkPrimaryContainer = Color(0xFF1F4E8C);
  static const Color darkOnPrimaryContainer = Color(0xFFD6E3FF);
  static const Color darkSecondary = Color(0xFF54DBCA);
  static const Color darkOnSecondary = Color(0xFF003732);
  static const Color darkSecondaryContainer = Color(0xFF005048);
  static const Color darkOnSecondaryContainer = Color(0xFFB4FFF2);
  static const Color darkTertiaryContainer = Color(0xFF6E3900);
  static const Color darkOnTertiaryContainer = Color(0xFFFFEDE3);
  static const Color darkError = Color(0xFFFFB4A9);
  static const Color darkOnError = Color(0xFF690002);
  static const Color darkErrorContainer = Color(0xFF930004);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD5);
  static const Color darkSurface = Color(0xFF101416);
  static const Color darkSurfaceContainerLowest = Color(0xFF0B0F11);
  static const Color darkSurfaceContainerLow = Color(0xFF191C1E);
  static const Color darkSurfaceContainer = Color(0xFF1D2022);
  static const Color darkSurfaceContainerHigh = Color(0xFF272A2D);
  static const Color darkOnSurface = Color(0xFFE0E3E6);
  static const Color darkOnSurfaceVariant = Color(0xFFC3C6D2);
  static const Color darkOutline = Color(0xFF8D919B);
  static const Color darkOutlineVariant = Color(0xFF434750);
  static const Color darkSuccess = Color(0xFF73DC82);
  static const Color darkSuccessContainer = Color(0xFF00531E);
  static const Color darkOnSuccessContainer = Color(0xFFC6FFC6);
}

class AppTypography {
  static TextStyle displayLgMobile(Color color) => GoogleFonts.poppins(
        fontSize: 32,
        height: 38 / 32,
        letterSpacing: -0.25,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle headlineLg(Color color) => GoogleFonts.poppins(
        fontSize: 28,
        height: 34 / 28,
        letterSpacing: -0.25,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle headlineMd(Color color) => GoogleFonts.poppins(
        fontSize: 24,
        height: 30 / 24,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle captionLg(Color color) => GoogleFonts.poppins(
        fontSize: 30,
        height: 38 / 30,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle captionMd(Color color) => GoogleFonts.poppins(
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle titleLg(Color color) => GoogleFonts.poppins(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle bodyLg(Color color) => GoogleFonts.inter(
        fontSize: 18,
        height: 27 / 18,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle bodyMd(Color color) => GoogleFonts.inter(
        fontSize: 18,
        height: 26 / 18,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle labelLg(Color color) => GoogleFonts.inter(
        fontSize: 16,
        height: 22 / 16,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle labelSm(Color color) => GoogleFonts.inter(
        fontSize: 13,
        height: 18 / 13,
        letterSpacing: 0.2,
        fontWeight: FontWeight.w600,
        color: color,
      );
}

ThemeData buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.lightSurface,
    colorScheme: const ColorScheme.light(
      primary: AppColors.lightPrimary,
      onPrimary: AppColors.lightOnPrimary,
      primaryContainer: AppColors.lightPrimaryContainer,
      onPrimaryContainer: AppColors.lightOnPrimaryContainer,
      secondary: AppColors.lightSecondary,
      onSecondary: AppColors.lightOnSecondary,
      secondaryContainer: AppColors.lightSecondaryContainer,
      onSecondaryContainer: AppColors.lightOnSecondaryContainer,
      error: AppColors.lightError,
      onError: AppColors.lightOnError,
      errorContainer: AppColors.lightErrorContainer,
      onErrorContainer: AppColors.lightOnErrorContainer,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightOnSurface,
      onSurfaceVariant: AppColors.lightOnSurfaceVariant,
      outline: AppColors.lightOutline,
      outlineVariant: AppColors.lightOutlineVariant,
    ),
    textTheme: _interTextTheme(ThemeData.light().textTheme),
  );
}

ThemeData buildDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkSurface,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkOnPrimary,
      primaryContainer: AppColors.darkPrimaryContainer,
      onPrimaryContainer: AppColors.darkOnPrimaryContainer,
      secondary: AppColors.darkSecondary,
      onSecondary: AppColors.darkOnSecondary,
      secondaryContainer: AppColors.darkSecondaryContainer,
      onSecondaryContainer: AppColors.darkOnSecondaryContainer,
      error: AppColors.darkError,
      onError: AppColors.darkOnError,
      errorContainer: AppColors.darkErrorContainer,
      onErrorContainer: AppColors.darkOnErrorContainer,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkOnSurface,
      onSurfaceVariant: AppColors.darkOnSurfaceVariant,
      outline: AppColors.darkOutline,
      outlineVariant: AppColors.darkOutlineVariant,
    ),
    textTheme: _interTextTheme(ThemeData.dark().textTheme),
  );
}
