import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PortalColors {
  static const navy = Color(0xFF0B1F3A);
  static const blue = Color(0xFF1264B0);
  static const blueDark = Color(0xFF0D5598);
  static const bright = Color(0xFF2F8DF4);
  static const pale = Color(0xFFEDF5FF);
  static const ink = Color(0xFF18283D);
  static const muted = Color(0xFF607086);
  static const line = Color(0xFFDCE5EF);
  static const bg = Color(0xFFF7FAFF);
  static const green = Color(0xFF16815C);
  static const greenDeep = Color(0xFF14815B);
  static const footer = Color(0xFF08192E);
  static const footerText = Color(0xFFC5D3E4);
  static const footerMuted = Color(0xFF9FB0C5);
  static const ctaEnd = Color(0xFF125CA0);
  static const heading = Color(0xFF354B64);
  static const body = Color(0xFF40536B);
  static const fieldBorder = Color(0xFFCCD9E7);
  static const outlineBorder = Color(0xFFC8D9EC);
  static const tableHead = Color(0xFFEFF6FF);
  static const tableLine = Color(0xFFE8EEF5);
  static const coverage = Color(0xFFF4F8FC);
  static const eyebrow = Color(0xFF145CA2);
  static const eyebrowBg = Color(0xFFE3F0FF);
  static const eyebrowLine = Color(0xFFCFE4FF);
  static const trust = Color(0xFF52657D);
  static const navLink = Color(0xFF3C4D63);
  static const lightButton = Color(0xFF104F8A);
  static const ctaBorder = Color(0xFF8FB4D9);
  static const ctaText = Color(0xFFD6E5F5);
  static const ctaKicker = Color(0xFF8FC6FF);
  static const unavailable = Color(0xFF9AA7B5);
  static const planBronzeIcon = Color(0xFFEEF4FB);
  static const planBronzeIconFg = Color(0xFF4B6582);
  static const planSilverIcon = Color(0xFFE7F2FF);
  static const planGoldIcon = Color(0xFFE8F8F2);
  static const heroStart = Color(0xFFF6FAFF);
  static const heroEnd = Color(0xFFEDF5FF);
}

TextStyle portalText({
  double size = 16,
  FontWeight weight = FontWeight.w400,
  Color color = PortalColors.ink,
  double height = 1.5,
  double letterSpacing = 0,
}) {
  return GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}
