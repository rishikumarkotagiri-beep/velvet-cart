import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

enum VelvetThemePreset {
  roseChampagne,
  lavenderCloud,
  peachSorbet,
}

class VelvetPalette {
  final String id;
  final String name;
  final String subtitle;
  final Color primary;
  final Color primaryDark;
  final Color secondary;
  final Color accent;
  final Color scaffoldBg;
  final Color cardBg;
  final Color softTint;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color success;
  final Color warning;
  final Color danger;
  final List<Color> heroGradient;
  final List<Color> subtleGradient;

  const VelvetPalette({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.primary,
    required this.primaryDark,
    required this.secondary,
    required this.accent,
    required this.scaffoldBg,
    required this.cardBg,
    required this.softTint,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.success,
    required this.warning,
    required this.danger,
    required this.heroGradient,
    required this.subtleGradient,
  });

  static const roseChampagne = VelvetPalette(
    id: 'roseChampagne',
    name: 'Rose Champagne',
    subtitle: 'Silk blush, berry velvet & champagne gold',
    primary: Color(0xFFE84A7F),
    primaryDark: Color(0xFF9D174D),
    secondary: Color(0xFFD8A47F),
    accent: Color(0xFF9333EA),
    scaffoldBg: Color(0xFFFFF8FA),
    cardBg: Color(0xFFFFFFFF),
    softTint: Color(0xFFFCE7F3),
    border: Color(0xFFF7D6E4),
    textPrimary: Color(0xFF2D1220),
    textSecondary: Color(0xFF7A5164),
    success: Color(0xFF059669),
    warning: Color(0xFFD97706),
    danger: Color(0xFFE11D48),
    heroGradient: [Color(0xFFE84A7F), Color(0xFFC026D3), Color(0xFF9D174D)],
    subtleGradient: [Color(0xFFFFF1F6), Color(0xFFFDF2F8), Color(0xFFFAF5FF)],
  );

  static const lavenderCloud = VelvetPalette(
    id: 'lavenderCloud',
    name: 'Lavender Cloud',
    subtitle: 'Dreamy lilac, amethyst glow & pearl white',
    primary: Color(0xFF8B5CF6),
    primaryDark: Color(0xFF5B21B6),
    secondary: Color(0xFFEC4899),
    accent: Color(0xFF6366F1),
    scaffoldBg: Color(0xFFFAF8FF),
    cardBg: Color(0xFFFFFFFF),
    softTint: Color(0xFFEDE9FE),
    border: Color(0xFFE2D9FB),
    textPrimary: Color(0xFF1E1338),
    textSecondary: Color(0xFF6B5A8E),
    success: Color(0xFF059669),
    warning: Color(0xFFD97706),
    danger: Color(0xFFE11D48),
    heroGradient: [Color(0xFF8B5CF6), Color(0xFFEC4899), Color(0xFF6D28D9)],
    subtleGradient: [Color(0xFFF5F3FF), Color(0xFFFAF5FF), Color(0xFFFDF2F8)],
  );

  static const peachSorbet = VelvetPalette(
    id: 'peachSorbet',
    name: 'Peach Sorbet',
    subtitle: 'Sunlit coral, warm apricot & cream gold',
    primary: Color(0xFFF43F5E),
    primaryDark: Color(0xFF9F1239),
    secondary: Color(0xFFF59E0B),
    accent: Color(0xFFEA580C),
    scaffoldBg: Color(0xFFFFF9F6),
    cardBg: Color(0xFFFFFFFF),
    softTint: Color(0xFFFFEDD5),
    border: Color(0xFFFED7AA),
    textPrimary: Color(0xFF331814),
    textSecondary: Color(0xFF825850),
    success: Color(0xFF059669),
    warning: Color(0xFFD97706),
    danger: Color(0xFFDC2626),
    heroGradient: [Color(0xFFFB7185), Color(0xFFF97316), Color(0xFFBE123C)],
    subtleGradient: [Color(0xFFFFF1F2), Color(0xFFFFF7ED), Color(0xFFFFFBEB)],
  );

  static VelvetPalette fromKey(String key) {
    switch (key) {
      case 'lavenderCloud':
        return lavenderCloud;
      case 'peachSorbet':
        return peachSorbet;
      case 'roseChampagne':
      default:
        return roseChampagne;
    }
  }
}

class VelvetTheme {
  static ThemeData buildTheme(VelvetPalette palette) {
    final baseText = GoogleFonts.plusJakartaSansTextTheme();
    final headlineStyle = GoogleFonts.playfairDisplay(
      color: palette.textPrimary,
      fontWeight: FontWeight.w700,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: palette.scaffoldBg,
      colorScheme: ColorScheme.light(
        primary: palette.primary,
        secondary: palette.secondary,
        tertiary: palette.accent,
        surface: palette.cardBg,
        error: palette.danger,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: palette.textPrimary,
      ),
      textTheme: baseText.copyWith(
        displaySmall: headlineStyle.copyWith(fontSize: 28),
        headlineMedium: headlineStyle.copyWith(fontSize: 24),
        headlineSmall: headlineStyle.copyWith(fontSize: 20),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: palette.textPrimary,
        ),
        bodySmall: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          color: palette.textSecondary,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.scaffoldBg,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.playfairDisplay(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: GoogleFonts.plusJakartaSans(
          color: palette.textSecondary.withValues(alpha: 0.65),
          fontSize: 14,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: palette.primary, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.softTint,
        selectedColor: palette.primary,
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: palette.textPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
          side: BorderSide(color: palette.border),
        ),
      ),
    );
  }
}
