import 'package:flutter/material.dart';

// Central color palette for code_tutor to keep all screens consistent.
class AppColors {
  static const Color primary = Color(0xFF1E3A8A);      // Deep indigo for app bars & main actions
  static const Color accent = Color(0xFF0D9488);       // Teal for flip cards & highlights
  static const Color background = Color(0xFFF8FAFC);   // Soft light gray screen background
  static const Color cardSurface = Colors.white;       // Clean white card background
  static const Color textPrimary = Color(0xFF0F172A);  // Dark slate for readable text
  static const Color textSecondary = Color(0xFF475569);// Muted gray for subtitles/hints
  static const Color surface = Color(0xFFF8FAFC);
  static const Color cardBack = Color(0xFFEFF4FA);
  static const Color synced = Color(0xFF2E7D32);
  static const Color pending = Color(0xFFEF6C00);

  // Status colors for online/offline badges and HTTP response banners
  static const Color success = Color(0xFF16A34A);      // 200 OK / Synced
  static const Color warning = Color(0xFFD97706);      // 204 / Offline pending sync
  static const Color error = Color(0xFFDC2626);        // 400 / 500 errors
}
