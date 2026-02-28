import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VendoraColors {
  static const Color brownDark      = Color(0xFF291C0E);
  static const Color brownMocha     = Color(0xFF6E473B);
  static const Color brownTaupe     = Color(0xFFA78D78);
  static const Color creamBg        = Color(0xFFE1D4C2);
  static const Color brownSubtext   = Color(0xFF7A5A4E);
  static const Color beigeText      = Color(0xFFF3E6D3);
  static const Color beigeSoft      = Color(0xFFE9D7C1);
  static const Color mocaBrown      = Color(0xFF3B2417);
  static const Color beige          = Color(0xFFF3E6D6);
  static const Color splashBeige    = Color(0xFFEADBC8);
  static const Color coffeePrimary  = Color(0xFF6F4E37);
  static const Color coffeeDark     = Color(0xFF4E342E);
  static const Color success        = Color(0xFF4CAF50);
  static const Color warning        = Color(0xFFFFC107);
  static const Color error          = Color(0xFFE53935);
  static const Color info           = Color(0xFF1E88E5);
}

class VendoraTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: VendoraColors.coffeePrimary,
        onPrimary: VendoraColors.beige,
        primaryContainer: VendoraColors.brownMocha,
        onPrimaryContainer: VendoraColors.beigeText,
        secondary: VendoraColors.brownTaupe,
        onSecondary: VendoraColors.brownDark,
        secondaryContainer: VendoraColors.beigeSoft,
        onSecondaryContainer: VendoraColors.brownDark,
        surface: VendoraColors.creamBg,
        onSurface: VendoraColors.brownDark,
        error: VendoraColors.error,
        onError: Colors.white,
        background: VendoraColors.creamBg,
        onBackground: VendoraColors.brownDark,
      ),
      scaffoldBackgroundColor: VendoraColors.creamBg,
      textTheme: TextTheme(
        displayLarge:   GoogleFonts.playfairDisplay(color: VendoraColors.brownDark, fontWeight: FontWeight.bold),
        displayMedium:  GoogleFonts.playfairDisplay(color: VendoraColors.brownDark, fontWeight: FontWeight.w600),
        headlineLarge:  GoogleFonts.playfairDisplay(color: VendoraColors.brownDark, fontWeight: FontWeight.bold),
        headlineMedium: GoogleFonts.playfairDisplay(color: VendoraColors.brownDark, fontWeight: FontWeight.w600),
        titleLarge:     GoogleFonts.lato(color: VendoraColors.brownDark, fontWeight: FontWeight.w700),
        titleMedium:    GoogleFonts.lato(color: VendoraColors.brownDark, fontWeight: FontWeight.w600),
        bodyLarge:      GoogleFonts.lato(color: VendoraColors.brownDark),
        bodyMedium:     GoogleFonts.lato(color: VendoraColors.brownSubtext),
        bodySmall:      GoogleFonts.lato(color: VendoraColors.brownTaupe, fontSize: 12),
        labelLarge:     GoogleFonts.lato(color: VendoraColors.brownDark, fontWeight: FontWeight.w600, letterSpacing: 0.5),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: VendoraColors.brownDark,
        foregroundColor: VendoraColors.beige,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.playfairDisplay(
            color: VendoraColors.beige, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: VendoraColors.coffeePrimary,
          foregroundColor: VendoraColors.beige,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.lato(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: VendoraColors.coffeePrimary,
          side: const BorderSide(color: VendoraColors.coffeePrimary, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VendoraColors.beige,
        border:        OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: VendoraColors.brownTaupe)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: VendoraColors.brownTaupe, width: 1.2)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: VendoraColors.coffeePrimary, width: 2)),
        errorBorder:   OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: VendoraColors.error)),
        labelStyle: GoogleFonts.lato(color: VendoraColors.brownSubtext),
        hintStyle:  GoogleFonts.lato(color: VendoraColors.brownTaupe),
        prefixIconColor: VendoraColors.brownMocha,
      ),
      cardTheme: CardThemeData(
        color: VendoraColors.beige,
        elevation: 2,
        shadowColor: VendoraColors.brownMocha.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: VendoraColors.brownDark,
        selectedItemColor: VendoraColors.beige,
        unselectedItemColor: VendoraColors.brownTaupe,
        type: BottomNavigationBarType.fixed,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: VendoraColors.brownDark,
        contentTextStyle: GoogleFonts.lato(color: VendoraColors.beige),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}