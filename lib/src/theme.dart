import 'package:flutter/material.dart';

/// Modern African marketplace design system — WeAfrica
///
/// Inspired by contemporary African tech aesthetics:
/// warm earth tones, vibrant accents, smooth Material 3.
class WeAfricaTheme {
  WeAfricaTheme._();

  // ─── Brand Colors ───
  static const Color primary = Color(0xFF006D43);
  static const Color primaryLight = Color(0xFF00B37A);
  static const Color primaryDark = Color(0xFF004D2E);
  static const Color secondary = Color(0xFFFF7A00);
  static const Color secondaryLight = Color(0xFFFFA348);
  static const Color tertiary = Color(0xFF7C3AED);
  static const Color surface = Color(0xFFFAFAF8);
  static const Color surfaceDark = Color(0xFF0C0F14);
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF141821);

  // Compatibility aliases for files still referencing old names (must be after definitions)
  static const Color primaryGreen = primary;
  static const Color primaryGreenDark = primaryDark;
  static const Color primaryGreenLight = primaryLight;
  static const Color accentOrange = secondary;
  static const Color accentGold = Color(0xFFF59E0B);
  static const Color surfaceLight = surface;
  static const Color cardLight = card;
  static const Color cardDarkConst = cardDark;

  // ─── Gradients ───
  static const LinearGradient greenGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [tertiary, Color(0xFFA78BFA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── Radii ───
  static const double rXs = 8;
  static const double rSm = 12;
  static const double rMd = 16;
  static const double rLg = 20;
  static const double rXl = 24;
  static const double r2xl = 28;
  static const double rFull = 999;

  // ─── Spacing ───
  static const double sXs = 4;
  static const double sSm = 8;
  static const double sMd = 16;
  static const double sLg = 24;
  static const double sXl = 32;
  static const double s2xl = 48;

  static ThemeData get lightTheme => _buildLight();
  static ThemeData get darkTheme => _buildDark();

  static ThemeData _buildLight() {
    final cs = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      onPrimary: Colors.white,
      secondary: secondary,
      onSecondary: Colors.white,
      tertiary: tertiary,
      onTertiary: Colors.white,
      surface: surface,
      onSurface: const Color(0xFF1A1A1A),
      surfaceContainerHighest: const Color(0xFFF0F0EC),
      surfaceContainerLow: const Color(0xFFF5F5F2),
      surfaceContainer: const Color(0xFFEDEDE8),
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: surface,

      // ── Typography ──
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: cs.onSurface, letterSpacing: -0.5),
        displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: cs.onSurface, letterSpacing: -0.3),
        displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: cs.onSurface, letterSpacing: -0.2),
        headlineLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: cs.onSurface, letterSpacing: -0.2),
        headlineMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: cs.onSurface),
        headlineSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface),
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: cs.onSurface),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface),
        titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface),
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: cs.onSurface.withValues(alpha: 0.87)),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: cs.onSurface.withValues(alpha: 0.8)),
        bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: cs.onSurface.withValues(alpha: 0.6)),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface),
        labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurface.withValues(alpha: 0.7)),
        labelSmall: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: cs.onSurface.withValues(alpha: 0.5)),
      ),

      // ── AppBar ──
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20, fontWeight: FontWeight.w700,
          color: cs.onSurface, letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: cs.onSurface, size: 24),
      ),

      // ── Cards ──
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(rLg),
          side: BorderSide(color: Colors.black.withValues(alpha: 0.04)),
        ),
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
      ),

      // ── Buttons ──
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rMd)),
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.1),
          splashFactory: InkRipple.splashFactory,
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rMd)),
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          splashFactory: InkRipple.splashFactory,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rMd)),
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          side: BorderSide(color: cs.outline.withValues(alpha: 0.3)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          splashFactory: InkRipple.splashFactory,
        ),
      ),

      // ── Input fields ──
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF3F3F1),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rMd),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rMd),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rMd),
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rMd),
          borderSide: BorderSide(color: cs.error, width: 1),
        ),
        hintStyle: TextStyle(color: cs.onSurface.withValues(alpha: 0.35), fontSize: 14),
        labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface.withValues(alpha: 0.6)),
      ),

      // ── Chips ──
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rFull)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        side: BorderSide.none,
        elevation: 0,
        backgroundColor: cs.surfaceContainerHighest,
        selectedColor: cs.primary.withValues(alpha: 0.12),
      ),

      // ── Bottom nav ──
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: card,
        indicatorColor: cs.primary.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cs.primary);
          }
          return TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: cs.onSurface.withValues(alpha: 0.5));
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: cs.primary, size: 24);
          }
          return IconThemeData(color: cs.onSurface.withValues(alpha: 0.5), size: 24);
        }),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        backgroundColor: card,
        selectedItemColor: cs.primary,
        unselectedItemColor: cs.onSurface.withValues(alpha: 0.5),
        selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
      ),

      // ── Dialogs ──
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rXl)),
        elevation: 0,
        backgroundColor: card,
      ),

      // ── Snackbars ──
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rMd)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        contentTextStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        backgroundColor: const Color(0xFF1A1A1A),
      ),

      // ── Bottom sheets ──
      bottomSheetTheme: BottomSheetThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(rXl)),
        ),
        backgroundColor: card,
        showDragHandle: true,
      ),

      // ── Divider ──
      dividerTheme: DividerThemeData(
        space: 1,
        thickness: 0.5,
        color: cs.outline.withValues(alpha: 0.08),
      ),

      // ── Tabs ──
      tabBarTheme: TabBarThemeData(
        labelColor: cs.primary,
        unselectedLabelColor: cs.onSurface.withValues(alpha: 0.45),
        indicatorSize: TabBarIndicatorSize.label,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: cs.primary, width: 2.5),
        ),
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),

      // ── Floating action button ──
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        extendedPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        extendedTextStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    );
  }

  static ThemeData _buildDark() {
    final cs = ColorScheme.fromSeed(
      seedColor: primary,
      primary: const Color(0xFF34D399),
      onPrimary: const Color(0xFF00382A),
      secondary: const Color(0xFFFFA348),
      onSecondary: const Color(0xFF3D1A00),
      tertiary: const Color(0xFFA78BFA),
      onTertiary: const Color(0xFF1E004D),
      surface: surfaceDark,
      onSurface: const Color(0xFFE8E8E4),
      surfaceContainerHighest: const Color(0xFF1A1F26),
      surfaceContainerLow: const Color(0xFF12161C),
      surfaceContainer: const Color(0xFF161A22),
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: surfaceDark,
      textTheme: GoogleFonts.interTextTheme().copyWith(
        bodyMedium: TextStyle(fontSize: 14, color: cs.onSurface.withValues(alpha: 0.8)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceDark,
        foregroundColor: cs.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: cs.onSurface),
      ),
      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(rLg),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.04)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rMd)),
          minimumSize: const Size(double.infinity, 52),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF161A22),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(rMd), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rMd),
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardDark,
        indicatorColor: cs.primary.withValues(alpha: 0.15),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: cardDark,
        selectedItemColor: cs.primary,
        unselectedItemColor: cs.onSurface.withValues(alpha: 0.4),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(rXl)),
        ),
        backgroundColor: cardDark,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rMd)),
        backgroundColor: const Color(0xFF2A2A2A),
      ),
    );
  }
}

// ── Google Fonts helper (simplified – will use default system font if not added) ──
class GoogleFonts {
  GoogleFonts._();

  static TextTheme interTextTheme() {
    return const TextTheme(
      displayLarge: TextStyle(fontFamily: 'Inter'),
      displayMedium: TextStyle(fontFamily: 'Inter'),
      displaySmall: TextStyle(fontFamily: 'Inter'),
      headlineLarge: TextStyle(fontFamily: 'Inter'),
      headlineMedium: TextStyle(fontFamily: 'Inter'),
      headlineSmall: TextStyle(fontFamily: 'Inter'),
      titleLarge: TextStyle(fontFamily: 'Inter'),
      titleMedium: TextStyle(fontFamily: 'Inter'),
      titleSmall: TextStyle(fontFamily: 'Inter'),
      bodyLarge: TextStyle(fontFamily: 'Inter'),
      bodyMedium: TextStyle(fontFamily: 'Inter'),
      bodySmall: TextStyle(fontFamily: 'Inter'),
      labelLarge: TextStyle(fontFamily: 'Inter'),
      labelMedium: TextStyle(fontFamily: 'Inter'),
      labelSmall: TextStyle(fontFamily: 'Inter'),
    );
  }

  static TextStyle inter({double? fontSize, FontWeight? fontWeight, Color? color, double? letterSpacing}) {
    return TextStyle(
      fontFamily: 'Inter', fontSize: fontSize, fontWeight: fontWeight, color: color, letterSpacing: letterSpacing,
    );
  }
}