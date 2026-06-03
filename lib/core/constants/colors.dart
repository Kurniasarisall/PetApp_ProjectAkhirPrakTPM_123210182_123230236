import 'package:flutter/material.dart';

class AppColors {
  // ===== PRIMARY BRAND =====
  static const Color primary = Color(0xFF6FB1C7); // soft blue
  static const Color primaryDark = Color(0xFF4A90A4);
  static const Color primaryLight = Color(0xFFAED9E6);

  // ===== BACKGROUND =====
  static const Color background = Color(0xFFF4F6FB);
  static const Color surface = Colors.white;

  // ===== ACCENT =====
  static const Color accent = Color(0xFFDCCDE8); // pastel purple
  static const Color warm = Color(0xFFF8E8C7); // warm cream

  // ===== TEXT =====
  static const Color textDark = Color(0xFF2E3A42);
  static const Color textSoft = Color(0xFF67747D);
  static const Color textLight = Color(0xFF9AA6AC);

  // ===== CARD & BORDER =====
  static const Color card = Colors.white;
  static const Color border = Color(0xFFE6EAED);

  // ===== STATUS =====
  static const Color success = Color(0xFF4CAF50);
  static const Color danger = Color(0xFFE57373);
  static const Color warning = Color(0xFFFFB74D);

  // ===== GRADIENT (buat dashboard / header / button) =====
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6FB1C7), Color(0xFF8ED1E0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softGradient = LinearGradient(
    colors: [Color(0xFFF6F9FC), Color(0xFFEAF2F8)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
