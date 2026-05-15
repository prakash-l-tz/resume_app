import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryStart  = Color(0xFF6C3BDB);
  static const Color primaryEnd    = Color(0xFF9C5BF5);
  static const Color primary       = Color(0xFF7B4FE8);
  static const Color secondary     = Color(0xFF00C9A7);
  static const Color accent        = Color(0xFFFF6584);

  static const Color backgroundLight = Color(0xFFF8F7FF);
  static const Color backgroundDark  = Color(0xFF0F0E1A);
  static const Color surfaceLight    = Color(0xFFFFFFFF);
  static const Color surfaceDark     = Color(0xFF1C1A2E);
  static const Color cardDark        = Color(0xFF252339);

  static const Color textPrimary   = Color(0xFF1A1535);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight     = Color(0xFFFFFFFF);
  static const Color textMuted     = Color(0xFF9CA3AF);

  static const Color success = Color(0xFF10B981);
  static const Color error   = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info    = Color(0xFF3B82F6);

  // Template gradients – one per template
  static const List<List<Color>> templateGradients = [
    [Color(0xFF667EEA), Color(0xFF764BA2)],
    [Color(0xFF0093E9), Color(0xFF80D0C7)],
    [Color(0xFF11998E), Color(0xFF38EF7D)],
    [Color(0xFFFC5C7D), Color(0xFF6A3093)],
    [Color(0xFF1A1A2E), Color(0xFF16213E)],
    [Color(0xFFFF6B6B), Color(0xFFFFE66D)],
    [Color(0xFF2980B9), Color(0xFF6DD5FA)],
    [Color(0xFFDA44BB), Color(0xFF8921AA)],
    [Color(0xFFFF8008), Color(0xFFFFC837)],
    [Color(0xFF373B44), Color(0xFF4286F4)],
  ];

  static const Color glassWhite  = Color(0x1FFFFFFF);
  static const Color glassBorder = Color(0x40FFFFFF);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryStart, primaryEnd],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A1535), Color(0xFF0F0E1A)],
  );
}
