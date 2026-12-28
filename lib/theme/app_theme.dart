import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color darkBg = Color(0xFF141414);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkSurfaceAlt = Color(0xFF242220);
  static const Color darkBorder = Color(0xFF2E2C29);
  static const Color footerBottomBg = Color(0xFF0E0E0E);

  static const Color pageBg = Color(0xFFF6F4EF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color softSurface = Color(0xFFFBF9F5);
  static const Color cardBorder = Color(0xFFE6E2DA);
  static const Color divider = Color(0xFFEAE6DE);

  static const Color brandGreen = Color(0xFF52B748);
  static const Color brandGreenDark = Color(0xFF3E9435);
  static const Color brandGreenSoft = Color(0xFFEAF7E8);

  static const Color brandOrange = Color(0xFFEB7A1C);
  static const Color brandOrangeLight = Color(0xFFF5932E);
  static const Color brandOrangeDark = Color(0xFFD6640E);
  static const Color brandOrangeSoft = Color(0xFFFEF1E4);

  static const Color textDark = Color(0xFF1D1D1D);
  static const Color textBody = Color(0xFF525252);
  static const Color textMuted = Color(0xFF7B7B7B);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color textLightMuted = Color(0xFFBDB8B0);

  static const Color stockGreen = Color(0xFF2EAD4B);
  static const Color stockAmber = Color(0xFFE5A00D);
  static const Color badgeSlate = Color(0xFF8C8C8C);
  static const Color badgeBlue = Color(0xFF2B6CB0);
  static const Color whatsappGreen = Color(0xFF25A846);

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [brandOrangeLight, brandOrangeDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  AppTheme._();

  static const double maxContentWidth = 1280;

  static ThemeData build() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.pageBg,
      fontFamily: 'Inter',
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brandOrange,
        primary: AppColors.brandOrange,
        secondary: AppColors.brandGreen,
        surface: AppColors.cardBg,
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontWeight: FontWeight.w800,
          color: AppColors.textLight,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontWeight: FontWeight.w800,
          color: AppColors.textDark,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
        bodyMedium: TextStyle(
          color: AppColors.textBody,
          height: 1.5,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.brandOrange, width: 1.5),
        ),
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13.5),
      ),
    );
  }
}
