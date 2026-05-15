import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_colors.dart';

class AppTheme {
  static const double _radiusMD     = 12.0;
  static const double _radiusLG     = 20.0;
  static const double _radiusCircle = 100.0;

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      displayLarge:  GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w700, color: primary),
      displayMedium: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w700, color: primary),
      displaySmall:  GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w600, color: primary),
      headlineLarge:  GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600, color: primary),
      headlineMedium: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: primary),
      headlineSmall:  GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500, color: primary),
      titleLarge:  GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: primary),
      titleMedium: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: primary),
      titleSmall:  GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: secondary),
      bodyLarge:  GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: primary),
      bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: secondary),
      bodySmall:  GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: secondary),
      labelLarge:  GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: primary),
      labelMedium: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: secondary),
      labelSmall:  GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w400, color: secondary),
    );
  }

  // ── Light ────────────────────────────────────────────────────────────────────

  static ThemeData get lightTheme {
    // Explicit ColorScheme — no fromSeed so Material 3 never auto-generates blue tones.
    const cs = ColorScheme.light(
      primary:            AppColors.primary,
      onPrimary:          Colors.white,
      primaryContainer:   Color(0xFFEDE7FF),
      onPrimaryContainer: AppColors.textPrimary,
      secondary:          AppColors.secondary,
      onSecondary:        Colors.white,
      secondaryContainer: Color(0xFFD4F7EF),
      tertiary:           AppColors.primaryEnd,
      onTertiary:         Colors.white,
      error:              AppColors.error,
      onError:            Colors.white,
      surface:            Colors.white,
      onSurface:          AppColors.textPrimary,
      outline:            Color(0xFFD1C4F0),
      surfaceContainerHighest: Color(0xFFF3F0FF),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      textTheme: _buildTextTheme(AppColors.textPrimary, AppColors.textSecondary),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
            fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radiusMD)),
          textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_radiusMD),
            borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_radiusMD),
            borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_radiusMD),
            borderSide: const BorderSide(color: AppColors.primary, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_radiusMD),
            borderSide: const BorderSide(color: AppColors.error)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_radiusMD),
            borderSide: const BorderSide(color: AppColors.error, width: 2)),
        labelStyle: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14),
        hintStyle: GoogleFonts.inter(color: AppColors.textMuted, fontSize: 14),
      ),

      // Text cursor / selection
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: Color(0x447B4FE8),
        selectionHandleColor: AppColors.primary,
      ),

      // TabBar — explicitly purple so Material 3 never falls back to blue
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textMuted,
        indicatorColor: AppColors.primary,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(fontSize: 13),
        overlayColor: WidgetStateProperty.all(AppColors.primary.withValues(alpha: 0.08)),
      ),

      // Progress indicators
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        circularTrackColor: Color(0x22814FE8),
        linearTrackColor: Color(0x22814FE8),
        refreshBackgroundColor: Colors.white,
      ),

      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return Colors.grey.shade400;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary.withValues(alpha: 0.4);
          return Colors.grey.shade300;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      // Checkbox
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: const BorderSide(color: AppColors.textMuted, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),

      // Radio
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return AppColors.textMuted;
        }),
      ),

      // Cards
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radiusLG)),
        shadowColor: AppColors.primary.withValues(alpha: 0.1),
      ),

      // Bottom nav
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.primary.withValues(alpha: 0.08),
        selectedColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radiusCircle)),
      ),

      // Dialog text buttons → purple
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
      ),
    );
  }

  // ── Dark ─────────────────────────────────────────────────────────────────────

  static ThemeData get darkTheme {
    const cs = ColorScheme.dark(
      primary:            AppColors.primaryEnd,
      onPrimary:          Colors.white,
      primaryContainer:   Color(0xFF3D2478),
      onPrimaryContainer: Colors.white,
      secondary:          AppColors.secondary,
      onSecondary:        Colors.white,
      tertiary:           AppColors.primaryStart,
      onTertiary:         Colors.white,
      error:              AppColors.error,
      onError:            Colors.white,
      surface:            AppColors.surfaceDark,
      onSurface:          Colors.white,
      outline:            Color(0xFF4A4268),
      surfaceContainerHighest: AppColors.cardDark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      textTheme: _buildTextTheme(Colors.white, Colors.white70),

      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
            fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryEnd,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radiusMD)),
          textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardDark,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_radiusMD),
            borderSide: const BorderSide(color: Color(0xFF333248))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_radiusMD),
            borderSide: const BorderSide(color: Color(0xFF333248))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_radiusMD),
            borderSide: const BorderSide(color: AppColors.primaryEnd, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_radiusMD),
            borderSide: const BorderSide(color: AppColors.error)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_radiusMD),
            borderSide: const BorderSide(color: AppColors.error, width: 2)),
        labelStyle: GoogleFonts.inter(color: Colors.white60, fontSize: 14),
        hintStyle: GoogleFonts.inter(color: Colors.white38, fontSize: 14),
      ),

      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primaryEnd,
        selectionColor: Color(0x449C5BF5),
        selectionHandleColor: AppColors.primaryEnd,
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primaryEnd,
        unselectedLabelColor: Colors.white38,
        indicatorColor: AppColors.primaryEnd,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(fontSize: 13),
        overlayColor: WidgetStateProperty.all(AppColors.primaryEnd.withValues(alpha: 0.1)),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primaryEnd,
        circularTrackColor: Color(0x229C5BF5),
        linearTrackColor: Color(0x229C5BF5),
        refreshBackgroundColor: AppColors.cardDark,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primaryEnd;
          return Colors.grey.shade600;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primaryEnd.withValues(alpha: 0.45);
          return const Color(0xFF4A4268);
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primaryEnd;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: const BorderSide(color: Colors.white38, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primaryEnd;
          return Colors.white38;
        }),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radiusLG)),
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceDark,
        selectedItemColor: AppColors.primaryEnd,
        unselectedItemColor: Colors.white38,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.primaryEnd.withValues(alpha: 0.15),
        selectedColor: AppColors.primaryEnd,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radiusCircle)),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.primaryEnd),
      ),
    );
  }
}
