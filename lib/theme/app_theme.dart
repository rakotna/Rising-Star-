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
  static const Color bgIndigo = Color(0xFF1B1464);
  static const Color bgPurple = Color(0xFF2B1A7E);
  static const Color bgMagenta = Color(0xFF8A2A6B);
  static const Color brandCyan = Color(0xFF19D3F5);
  static const Color brandBlue = Color(0xFF5B38D4);
  static const Color brandTeal = Color(0xFF19D3F5);
  static const Color brandViolet = Color(0xFF7B4DFF);
  static const Color brandPink = Color(0xFFFF3D8B);
  static const Color accentGold = Color(0xFFFFD84D);
  static const Color btnBlue = Color(0xFF1E6CF0);
  static const Color btnPink = Color(0xFFE0246F);
  static const Color surface = Color(0xFF1B1464);
  static const Color onSurface = Color(0xFFFFFFFF);
  static const Color onSurfaceSecondary = Color(0xFFD3D0EE);
  static const Color surfaceContainer = Color(0xFF271E6E);
  static const Color primary = Color(0xFF5B38D4);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFFF4D4F);
  static const Color outline = Color(0xFF4F468C);
  static const Color glassFill = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color navFill = Color(0xD1150F48);
  static const Color navBorder = Color(0x2EFFFFFF);
  static const Color chipActiveFill = Color(0xFF24196C);
  static const Color brandBg = Color(0xFF1B1464);
  static const Color emergencyRed = Color(0xFFE0246F);
  static const Color confirmGreen = Color(0xFF42D6A4);
  static const LinearGradient brandGradient = LinearGradient(
    colors: [brandCyan, brandViolet, brandPink],
    stops: [0, 0.52, 1],
  );
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [btnBlue, brandViolet, btnPink],
    stops: [0, 0.5, 1],
  );
  static const LinearGradient avatarGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brandCyan, brandViolet, brandPink],
    stops: [0, 0.55, 1],
  );

  // Light Material 3 tokens.
  static const Color lightPrimary = Color(0xFF5B38D4);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFE8E0FF);
  static const Color lightOnPrimaryContainer = Color(0xFF271454);
  static const Color lightSecondary = Color(0xFF087E8B);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFC9F4F7);
  static const Color lightOnSecondaryContainer = Color(0xFF00363C);
  static const Color lightTertiaryContainer = Color(0xFFFFDCC3);
  static const Color lightOnTertiaryContainer = Color(0xFF2F1500);
  static const Color lightError = Color(0xFFBB1713);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFFFDAD5);
  static const Color lightOnErrorContainer = Color(0xFF410001);
  static const Color lightSurface = Color(0xFFF7F5FF);
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFF2F4F7);
  static const Color lightSurfaceContainer = Color(0xFFECEEF1);
  static const Color lightSurfaceContainerHigh = Color(0xFFE6E8EB);
  static const Color lightOnSurface = Color(0xFF211A39);
  static const Color lightOnSurfaceVariant = Color(0xFF625C78);
  static const Color lightOutline = Color(0xFF817A99);
  static const Color lightOutlineVariant = Color(0xFFD2CCE4);
  static const Color lightSuccess = Color(0xFF087E63);
  static const Color lightSuccessContainer = Color(0xFFB8F2D8);
  static const Color lightOnSuccessContainer = Color(0xFF003829);

  // Dark Material 3 tokens, matching the indigo SignMada visual identity.
  static const Color darkPrimary = Color(0xFF9C7AFF);
  static const Color darkOnPrimary = Color(0xFFFFFFFF);
  static const Color darkPrimaryContainer = Color(0xFF352477);
  static const Color darkOnPrimaryContainer = Color(0xFFE8DEFF);
  static const Color darkSecondary = Color(0xFF3BE3FF);
  static const Color darkOnSecondary = Color(0xFF003640);
  static const Color darkSecondaryContainer = Color(0xFF124A68);
  static const Color darkOnSecondaryContainer = Color(0xFFCCF7FF);
  static const Color darkTertiaryContainer = Color(0xFF6E3900);
  static const Color darkOnTertiaryContainer = Color(0xFFFFEDE3);
  static const Color darkError = Color(0xFFFF6B91);
  static const Color darkOnError = Color(0xFF3A001A);
  static const Color darkErrorContainer = Color(0xFF751D46);
  static const Color darkOnErrorContainer = Color(0xFFFFD9E4);
  static const Color darkSurface = Color(0xFF1B1464);
  static const Color darkSurfaceContainerLowest = Color(0xFF201866);
  static const Color darkSurfaceContainerLow = Color(0xD1271E6E);
  static const Color darkSurfaceContainer = Color(0xD12E2477);
  static const Color darkSurfaceContainerHigh = Color(0xE13B3281);
  static const Color darkOnSurface = Color(0xFFFFFFFF);
  static const Color darkOnSurfaceVariant = Color(0xFFD3D0EE);
  static const Color darkOutline = Color(0xFF8377C3);
  static const Color darkOutlineVariant = Color(0x664F468C);
  static const Color darkSuccess = Color(0xFF64E5B5);
  static const Color darkSuccessContainer = Color(0xFF145445);
  static const Color darkOnSuccessContainer = Color(0xFFD5FFF0);
}

class AppTypography {
  static TextStyle displayLgMobile(Color color) => GoogleFonts.poppins(
        fontSize: 30,
        height: 36 / 30,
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
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle titleMd(Color color) => GoogleFonts.poppins(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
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
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle bodyMd(Color color) => GoogleFonts.inter(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle labelLg(Color color) => GoogleFonts.inter(
        fontSize: 16,
        height: 20 / 16,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle labelMd(Color color) => GoogleFonts.inter(
        fontSize: 14,
        height: 18 / 14,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle labelSm(Color color) => GoogleFonts.inter(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.4,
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
    scaffoldBackgroundColor: Colors.transparent,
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
