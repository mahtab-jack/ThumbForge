import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final ValueNotifier<ThemeMode> appThemeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.dark);

class KineticColors {
  static const Color background = Color(0xFF000000);
  static const Color foreground = Color(0xFFF5F6FA);
  static const Color muted = Color(0xFF0E0E16);
  static const Color mutedForeground = Color(0xFF989BB0);
  static const Color accent = Color(0xFF7C4DFF);
  static const Color accentSecondary = Color(0xFFC4C6D2);
  static const Color accentForeground = Color(0xFFFFFFFF);
  static const Color border = Color(0x26FFFFFF);
  static const Color borderLight = Color(0x40FFFFFF);
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
}

class KineticPalette {
  final bool isDark;
  final Color background;
  final Color foreground;
  final Color surface;
  final Color muted;
  final Color mutedForeground;
  final Color accent;
  final Color accentForeground;
  final Color border;
  final Color borderLight;

  const KineticPalette({
    required this.isDark,
    required this.background,
    required this.foreground,
    required this.surface,
    required this.muted,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.border,
    required this.borderLight,
  });

  static KineticPalette of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      // AMOLED Liquid Glass (matching app icon: obsidian + frosted silver + violet)
      return const KineticPalette(
        isDark: true,
        background: Color(0xFF000000),
        foreground: Color(0xFFF5F6FA),
        surface: Color(0x1AFFFFFF),
        muted: Color(0xFF0D0D14),
        mutedForeground: Color(0xFF9A9DB2),
        accent: Color(0xFF7C4DFF),
        accentForeground: Color(0xFFFFFFFF),
        border: Color(0x24FFFFFF),
        borderLight: Color(0x40FFFFFF),
      );
    } else {
      // Light Liquid Glass (matching app icon: frosted silver-grey + violet)
      return const KineticPalette(
        isDark: false,
        background: Color(0xFFECEEF6),
        foreground: Color(0xFF12121A),
        surface: Color(0xCCFFFFFF),
        muted: Color(0xFFE1E4F0),
        mutedForeground: Color(0xFF5A5E75),
        accent: Color(0xFF6D3DE0),
        accentForeground: Color(0xFFFFFFFF),
        border: Color(0xFFD0D4E4),
        borderLight: Color(0xFFFFFFFF),
      );
    }
  }

  BoxDecoration glassDecoration({
    bool active = false,
    bool hovered = false,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.zero,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: active ? 0.10 : (hovered ? 0.07 : 0.04)),
          accent.withValues(alpha: active ? 0.14 : 0.02),
        ],
      ),
      border: Border.all(
        color: active
            ? accent.withValues(alpha: 0.75)
            : (hovered ? borderLight : border),
        width: 1.5,
      ),
    );
  }
}

class KineticTheme {
  static ThemeData get darkTheme {
    final darkBase = ThemeData.dark();
    return darkBase.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF000000),
      primaryColor: KineticColors.accent,
      dividerColor: const Color(0x24FFFFFF),
      textTheme: GoogleFonts.spaceGroteskTextTheme(darkBase.textTheme).apply(
        bodyColor: const Color(0xFFF5F6FA),
        displayColor: const Color(0xFFF5F6FA),
      ),
      colorScheme: const ColorScheme.dark(
        surface: Color(0xFF0D0D14),
        primary: KineticColors.accent,
        onPrimary: KineticColors.accentForeground,
        secondary: Color(0xFFC4C6D2),
        onSecondary: Color(0xFF111118),
        onSurface: Color(0xFFF5F6FA),
      ),
    );
  }

  static ThemeData get lightTheme {
    final lightBase = ThemeData.light();
    return lightBase.copyWith(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFECEEF6),
      primaryColor: const Color(0xFF6D3DE0),
      dividerColor: const Color(0xFFD0D4E4),
      textTheme: GoogleFonts.spaceGroteskTextTheme(lightBase.textTheme).apply(
        bodyColor: const Color(0xFF12121A),
        displayColor: const Color(0xFF12121A),
      ),
      colorScheme: const ColorScheme.light(
        surface: Color(0xFFE1E4F0),
        primary: Color(0xFF6D3DE0),
        onPrimary: Color(0xFFFFFFFF),
        secondary: Color(0xFF9E8CFF),
        onSecondary: Color(0xFF12121A),
        onSurface: Color(0xFF12121A),
      ),
    );
  }

  // Display Typography Tokens
  static TextStyle displayLarge = GoogleFonts.spaceGrotesk(
    fontSize: 48,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.5,
    height: 0.95,
  );

  static TextStyle displayMedium = GoogleFonts.spaceGrotesk(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.0,
    height: 1.0,
  );

  static TextStyle sectionTitle = GoogleFonts.spaceGrotesk(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    height: 1.1,
  );

  static TextStyle cardTitle = GoogleFonts.spaceGrotesk(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  static TextStyle bodyText = GoogleFonts.spaceGrotesk(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  static TextStyle buttonText = GoogleFonts.spaceGrotesk(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );

  static TextStyle labelSmall = GoogleFonts.spaceGrotesk(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
  );

  static TextStyle massiveNumber = GoogleFonts.spaceGrotesk(
    fontSize: 72,
    fontWeight: FontWeight.w900,
    letterSpacing: -3.0,
    height: 0.85,
  );
}
