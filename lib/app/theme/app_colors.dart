import 'package:flutter/material.dart';

/// Centralized color palette for Vibora
/// Modern, minimalistic, premium aesthetic featuring deep navy/charcoal
/// backgrounds, soft blue/cyan accents, and glassmorphic surfaces.
class AppColors {
  AppColors._();

  // Backgrounds
  static const Color background = Color(0xFF090D16);
  static const Color backgroundSecondary = Color(0xFF0E1422);
  static const Color surface = Color(0xFF141C2E);
  static const Color surfaceSecondary = Color(0xFF1B253B);
  static const Color surfaceElevated = Color(0xFF22304C);

  // Brand Accents
  static const Color primary = Color(0xFF00D2FF); // Cyan / Electric Blue
  static const Color primaryGlow = Color(0x6600D2FF);
  static const Color secondary = Color(0xFF38BDF8); // Soft Sky Blue
  static const Color accent = Color(0xFF6366F1); // Indigo / Violet Accent
  static const Color accentPurple = Color(0xFFA855F7); // Neon Purple Accent

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00D2FF), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF38BDF8), Color(0xFF6366F1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [
      Color(0x1FFFFFFF),
      Color(0x0AFFFFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGlowGradient = LinearGradient(
    colors: [
      Color(0x2200D2FF),
      Color(0x0500D2FF),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Glassmorphic Surface Colors
  static const Color glassSurface = Color(0x14FFFFFF); // ~8% white
  static const Color glassSurfaceLight = Color(0x24FFFFFF); // ~14% white
  static const Color glassBorder = Color(0x1FFFFFFF); // ~12% white
  static const Color glassBorderGlow = Color(0x4D00D2FF); // 30% primary glow

  // Text Colors
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textDisabled = Color(0xFF475569);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Bottom Navigation Specific
  static const Color navBarBackground = Color(0xCC0E1422);
  static const Color navBarSelected = Color(0xFF00D2FF);
  static const Color navBarUnselected = Color(0xFF64748B);
  static const Color centerButtonGlow = Color(0x8000D2FF);
}
