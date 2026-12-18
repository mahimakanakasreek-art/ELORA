import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  // Official ELORA Brand Palette
  static const Color forestGreen = Color(0xFF1B4332);
  static const Color sageGreen = Color(0xFF7D9B76);
  static const Color mutedForestGreen = Color(0xFF2D6A4F);
  static const Color lightSage = Color(0xFFB7C9B0);
  static const Color paleGreen = Color(0xFFD8E8D3);
  static const Color warmIvory = Color(0xFFFAF7F2);
  static const Color softBeige = Color(0xFFF0EBE3);
  static const Color warmBeige = Color(0xFFE8DDD0);
  static const Color stone = Color(0xFF9E9789);
  static const Color charcoal = Color(0xFF2D3436);
  static const Color darkGrey = Color(0xFF363D40);
  static const Color midGrey = Color(0xFF636E72);
  static const Color mocha = Color(0xFF795548);
  static const Color mutedRose = Color(0xFFC4867B);
  static const Color warmAmber = Color(0xFFD4A853);
  static const Color errorRed = Color(0xFFB00020);
  static const Color successGreen = Color(0xFF2E7D32);

  // Rank Colors
  static const Color bronze = Color(0xFFCD7F32);
  static const Color silver = Color(0xFF9EA5AD);
  static const Color gold = Color(0xFFD4A853);
  static const Color platinum = Color(0xFF8FB8CA);
  static const Color diamond = Color(0xFF56C2E6);
  static const Color emerald = Color(0xFF2E9E6B);
  static const Color ruby = Color(0xFF9B111E);
  static const Color sapphire = Color(0xFF1E56A0);
  static const Color obsidian = Color(0xFF3A3A52);
  static const Color mythic = Color(0xFF7B2FBE);

  // Midnight Forest
  static const Color mfPrimary = Color(0xFF1B4332);
  static const Color mfSecondary = Color(0xFF6B8E6B);
  static const Color mfSilver = Color(0xFFC5CDD1);

  // Soft Earth
  static const Color sePrimary = Color(0xFF795548);
  static const Color seSecondary = Color(0xFFC4867B);

  // Ocean Blue
  static const Color obPrimary = Color(0xFF1B3A5C);
  static const Color obSecondary = Color(0xFF5C82A6);

  // Sage Calm
  static const Color scPrimary = Color(0xFF5B7B56);
  static const Color scSecondary = Color(0xFF7D9B76);

  // Lavender Haze
  static const Color lhPrimary = Color(0xFF6B4E71);
  static const Color lhSecondary = Color(0xFFB39BC8);

  // Monochrome
  static const Color monoPrimary = Color(0xFF212121);
  static const Color monoSecondary = Color(0xFF757575);
}

class AppTheme {
  AppTheme._();

  static const List<String> fontStyles = [
    'Raleway & Lato',
    'Poppins & Inter',
    'Playfair & Nunito',
    'Montserrat & Open Sans',
  ];

  static TextStyle _displayFont(String fontStyle, TextStyle base) {
    switch (fontStyle) {
      case 'Poppins & Inter':
        return GoogleFonts.poppins(textStyle: base);
      case 'Playfair & Nunito':
        return GoogleFonts.playfairDisplay(textStyle: base);
      case 'Montserrat & Open Sans':
        return GoogleFonts.montserrat(textStyle: base);
      case 'Raleway & Lato':
      default:
        return GoogleFonts.raleway(textStyle: base);
    }
  }

  static TextStyle _bodyFont(String fontStyle, TextStyle base) {
    switch (fontStyle) {
      case 'Poppins & Inter':
        return GoogleFonts.inter(textStyle: base);
      case 'Playfair & Nunito':
        return GoogleFonts.nunito(textStyle: base);
      case 'Montserrat & Open Sans':
        return GoogleFonts.openSans(textStyle: base);
      case 'Raleway & Lato':
      default:
        return GoogleFonts.lato(textStyle: base);
    }
  }

  static TextTheme _buildTextTheme(
      Color bodyColor, Color displayColor, String fontStyle) {
    return TextTheme(
      displayLarge: _displayFont(
        fontStyle,
        TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: displayColor,
          letterSpacing: -0.5,
        ),
      ),
      displayMedium: _displayFont(
        fontStyle,
        TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          color: displayColor,
        ),
      ),
      headlineLarge: _displayFont(
        fontStyle,
        TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: displayColor,
        ),
      ),
      headlineMedium: _displayFont(
        fontStyle,
        TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: displayColor,
        ),
      ),
      headlineSmall: _displayFont(
        fontStyle,
        TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: displayColor,
        ),
      ),
      titleLarge: _displayFont(
        fontStyle,
        TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: displayColor,
        ),
      ),
      titleMedium: _bodyFont(
        fontStyle,
        TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: bodyColor,
        ),
      ),
      titleSmall: _bodyFont(
        fontStyle,
        TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: bodyColor,
        ),
      ),
      bodyLarge: _bodyFont(
        fontStyle,
        TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: bodyColor,
        ),
      ),
      bodyMedium: _bodyFont(
        fontStyle,
        TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: bodyColor,
        ),
      ),
      bodySmall: _bodyFont(
        fontStyle,
        TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: bodyColor.withOpacity(0.7),
        ),
      ),
      labelLarge: _bodyFont(
        fontStyle,
        TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: bodyColor,
        ),
      ),
      labelSmall: _bodyFont(
        fontStyle,
        TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: bodyColor.withOpacity(0.7),
        ),
      ),
    );
  }

  static ThemeData buildNamedTheme({
    required String themeName,
    required Brightness brightness,
    Color? accentOverride,
    String fontStyle = 'Raleway & Lato',
  }) {
    final isDark = brightness == Brightness.dark;
    late Color primary;
    late Color secondary;
    late Color background;
    late Color surface;
    late Color onBackground;
    late Color outline;

    switch (themeName) {
      case 'Midnight Forest':
        primary = isDark ? const Color(0xFF5FA87E) : AppColors.mfPrimary;
        secondary = AppColors.mfSecondary;
        background = isDark ? const Color(0xFF141916) : AppColors.warmIvory;
        surface = isDark ? const Color(0xFF1E2621) : Colors.white;
        onBackground = isDark ? const Color(0xFFE6ECE8) : AppColors.charcoal;
        outline = isDark ? const Color(0xFF334239) : AppColors.warmBeige;
        break;
      case 'Soft Earth':
        primary = isDark ? const Color(0xFFD0A38E) : AppColors.sePrimary;
        secondary = AppColors.seSecondary;
        background = isDark ? const Color(0xFF1F1815) : const Color(0xFFFAF5EE);
        surface = isDark ? const Color(0xFF2B221E) : Colors.white;
        onBackground = isDark ? const Color(0xFFF3EAE2) : const Color(0xFF3B2B23);
        outline = isDark ? const Color(0xFF473932) : const Color(0xFFE5D7CA);
        break;
      case 'Ocean Blue':
        primary = isDark ? const Color(0xFF7CAEDB) : AppColors.obPrimary;
        secondary = AppColors.obSecondary;
        background = isDark ? const Color(0xFF111C28) : const Color(0xFFF3F7FA);
        surface = isDark ? const Color(0xFF1A2939) : Colors.white;
        onBackground = isDark ? const Color(0xFFE7EFF6) : const Color(0xFF14283C);
        outline = isDark ? const Color(0xFF2C4259) : const Color(0xFFD3E1EC);
        break;
      case 'Lavender Haze':
        primary = isDark ? const Color(0xFFC3A5DB) : AppColors.lhPrimary;
        secondary = AppColors.lhSecondary;
        background = isDark ? const Color(0xFF1A1620) : const Color(0xFFF7F4FA);
        surface = isDark ? const Color(0xFF26202F) : Colors.white;
        onBackground = isDark ? const Color(0xFFF0EBF5) : const Color(0xFF2C2233);
        outline = isDark ? const Color(0xFF3F354C) : const Color(0xFFE2D9EC);
        break;
      case 'Monochrome':
        primary = isDark ? const Color(0xFFE0E0E0) : AppColors.monoPrimary;
        secondary = AppColors.monoSecondary;
        background = isDark ? const Color(0xFF121212) : const Color(0xFFFAFAFA);
        surface = isDark ? const Color(0xFF1E1E1E) : Colors.white;
        onBackground = isDark ? const Color(0xFFF5F5F5) : const Color(0xFF1A1A1A);
        outline = isDark ? const Color(0xFF333333) : const Color(0xFFE0E0E0);
        break;
      case 'Sage Calm':
      default:
        primary = isDark ? AppColors.sageGreen : AppColors.scPrimary;
        secondary = AppColors.scSecondary;
        background = isDark ? const Color(0xFF1A201A) : AppColors.warmIvory;
        surface = isDark ? const Color(0xFF242C24) : Colors.white;
        onBackground = isDark ? const Color(0xFFEAF0E8) : AppColors.charcoal;
        outline = isDark ? const Color(0xFF374337) : AppColors.softBeige;
        break;
    }

    if (accentOverride != null) {
      primary = accentOverride;
    }

    final onPrimary = primary.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    final textTheme = _buildTextTheme(onBackground, onBackground, fontStyle);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: onPrimary,
        secondary: secondary,
        onSecondary: Colors.white,
        error: AppColors.errorRed,
        onError: Colors.white,
        surface: surface,
        onSurface: onBackground,
        outline: outline,
      ),
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onBackground,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: onBackground),
        titleTextStyle: _displayFont(
          fontStyle,
          TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: onBackground,
            letterSpacing: 0.3,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: outline.withOpacity(0.55), width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: onBackground.withOpacity(0.45),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: primary.withOpacity(0.15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: outline),
        ),
      ),
      dividerTheme: DividerThemeData(color: outline.withOpacity(0.5), thickness: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static ThemeData get lightTheme => buildNamedTheme(
        themeName: 'Sage Calm',
        brightness: Brightness.light,
      );

  static ThemeData get darkTheme => buildNamedTheme(
        themeName: 'Midnight Forest',
        brightness: Brightness.dark,
      );
}
