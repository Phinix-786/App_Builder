import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Core palette ──────────────────────────────────────────────
  static const Color bg         = Color(0xFF0E0E10);   // near-black canvas
  static const Color surface    = Color(0xFF1A1A1F);   // panel base
  static const Color surfaceAlt = Color(0xFF222228);   // raised panels
  static const Color border     = Color(0xFF2E2E38);   // subtle borders
  static const Color accent     = Color(0xFF5C6EFF);   // indigo accent
  static const Color accentGlow = Color(0x335C6EFF);   // accent glow
  static const Color accentHot  = Color(0xFFFF5C8A);   // hot pink highlight
  static const Color textPri    = Color(0xFFEAEAF0);   // primary text
  static const Color textSec    = Color(0xFF7A7A90);   // secondary text
  static const Color textMuted  = Color(0xFF44445A);   // muted text
  static const Color success    = Color(0xFF3ECFA0);   // green
  static const Color warning    = Color(0xFFFFB547);   // amber
  static const Color error      = Color(0xFFFF4C6A);   // red

  // ── Typography ────────────────────────────────────────────────
  static TextTheme get textTheme => TextTheme(
    displayLarge: GoogleFonts.spaceGrotesk(
        color: textPri, fontSize: 32, fontWeight: FontWeight.w700,
        letterSpacing: -1.2),
    displayMedium: GoogleFonts.spaceGrotesk(
        color: textPri, fontSize: 24, fontWeight: FontWeight.w700,
        letterSpacing: -0.8),
    displaySmall: GoogleFonts.spaceGrotesk(
        color: textPri, fontSize: 20, fontWeight: FontWeight.w600),
    headlineMedium: GoogleFonts.spaceGrotesk(
        color: textPri, fontSize: 16, fontWeight: FontWeight.w600),
    bodyLarge: GoogleFonts.inter(color: textPri, fontSize: 14),
    bodyMedium: GoogleFonts.inter(color: textSec, fontSize: 13),
    bodySmall: GoogleFonts.inter(color: textMuted, fontSize: 11),
    labelLarge: GoogleFonts.spaceGrotesk(
        color: textPri, fontSize: 13, fontWeight: FontWeight.w600,
        letterSpacing: 0.4),
  );

  // ── Material Theme ────────────────────────────────────────────
  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(
      surface: surface,
      primary: accent,
      secondary: accentHot,
      error: error,
    ),
    textTheme: textTheme,
    iconTheme: const IconThemeData(color: textSec, size: 18),
    dividerTheme: const DividerThemeData(color: border, thickness: 1),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: surfaceAlt,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border),
      ),
      textStyle: GoogleFonts.inter(color: textPri, fontSize: 12),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceAlt,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: accent, width: 1.5),
      ),
      labelStyle: GoogleFonts.inter(color: textSec, fontSize: 13),
      hintStyle: GoogleFonts.inter(color: textMuted, fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
  );
}
