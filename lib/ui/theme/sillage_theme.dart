import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Custom ThemeExtension carrying ATRA's (عَطْرَا) "Liquid Glass Luxury" visual tokens.
@immutable
class SillagePalette extends ThemeExtension<SillagePalette> {
  const SillagePalette({
    required this.isDark,
    required this.background,
    required this.backgroundElevated,
    required this.glassSurface,
    required this.glassSurfaceStrong,
    required this.specularBorderStart,
    required this.specularBorderEnd,
    required this.primaryAccent,
    required this.accentText,
    required this.onAccentButton,
    required this.accentButtonFill,
    required this.primaryText,
    required this.secondaryText,
    required this.warningColor,
    required this.successColor,
    required this.chipSurface,
  });

  final bool isDark;
  final Color background;
  final Color backgroundElevated;
  final Color glassSurface;
  final Color glassSurfaceStrong;
  final Color specularBorderStart;
  final Color specularBorderEnd;
  final Color primaryAccent;

  /// WCAG AA (>= 4.5:1) accessible accent text color on [background] & [glassSurface].
  final Color accentText;

  /// High-contrast primary button fill & foreground pair (>= 4.5:1).
  final Color accentButtonFill;
  final Color onAccentButton;

  final Color primaryText;
  final Color secondaryText;
  final Color warningColor;
  final Color successColor;
  final Color chipSurface;

  /// Obsidian Oud Noir (Dark Glass - Default for ATRA)
  static SillagePalette obsidianNoir = SillagePalette(
    isDark: true,
    background: const Color(0xFF0B0A0E),
    backgroundElevated: const Color(0xFF15131A),
    glassSurface: Colors.white.withValues(alpha: 0.07),
    glassSurfaceStrong: Colors.white.withValues(alpha: 0.12),
    specularBorderStart: const Color(0xFFD9B24C).withValues(alpha: 0.28),
    specularBorderEnd: Colors.white.withValues(alpha: 0.10),
    primaryAccent: const Color(0xFFD9B24C),
    accentText: const Color(0xFFEAD07A),
    accentButtonFill: const Color(0xFFD9B24C),
    onAccentButton: const Color(0xFF0B0A0E),
    primaryText: const Color(0xFFF6F3EC),
    secondaryText: const Color(0xFFA8A196),
    warningColor: const Color(0xFFF28B82),
    successColor: const Color(0xFF6DD58C),
    chipSurface: Colors.white.withValues(alpha: 0.09),
  );

  /// Alabaster Pearl Silk (Light Glass for ATRA)
  static SillagePalette alabasterSilk = SillagePalette(
    isDark: false,
    background: const Color(0xFFF7F4EE),
    backgroundElevated: const Color(0xFFEDE7DC),
    glassSurface: Colors.white.withValues(alpha: 0.72),
    glassSurfaceStrong: Colors.white.withValues(alpha: 0.88),
    specularBorderStart: const Color(0x52B48E3E),
    specularBorderEnd: const Color(0x33B48E3E),
    primaryAccent: const Color(0xFF966E1E),
    accentText: const Color(0xFF6E4F0E),
    accentButtonFill: const Color(0xFF755510),
    onAccentButton: const Color(0xFFFFFFFF),
    primaryText: const Color(0xFF1D1A16),
    secondaryText: const Color(0xFF6C655B),
    warningColor: const Color(0xFFB3261E),
    successColor: const Color(0xFF1B6E3A),
    chipSurface: const Color(0x16966E1E),
  );

  @override
  SillagePalette copyWith({
    bool? isDark,
    Color? background,
    Color? backgroundElevated,
    Color? glassSurface,
    Color? glassSurfaceStrong,
    Color? specularBorderStart,
    Color? specularBorderEnd,
    Color? primaryAccent,
    Color? accentText,
    Color? accentButtonFill,
    Color? onAccentButton,
    Color? primaryText,
    Color? secondaryText,
    Color? warningColor,
    Color? successColor,
    Color? chipSurface,
  }) {
    return SillagePalette(
      isDark: isDark ?? this.isDark,
      background: background ?? this.background,
      backgroundElevated: backgroundElevated ?? this.backgroundElevated,
      glassSurface: glassSurface ?? this.glassSurface,
      glassSurfaceStrong: glassSurfaceStrong ?? this.glassSurfaceStrong,
      specularBorderStart: specularBorderStart ?? this.specularBorderStart,
      specularBorderEnd: specularBorderEnd ?? this.specularBorderEnd,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      accentText: accentText ?? this.accentText,
      accentButtonFill: accentButtonFill ?? this.accentButtonFill,
      onAccentButton: onAccentButton ?? this.onAccentButton,
      primaryText: primaryText ?? this.primaryText,
      secondaryText: secondaryText ?? this.secondaryText,
      warningColor: warningColor ?? this.warningColor,
      successColor: successColor ?? this.successColor,
      chipSurface: chipSurface ?? this.chipSurface,
    );
  }

  @override
  SillagePalette lerp(covariant ThemeExtension<SillagePalette>? other, double t) {
    if (other is! SillagePalette) return this;
    return SillagePalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      background: Color.lerp(background, other.background, t)!,
      backgroundElevated:
          Color.lerp(backgroundElevated, other.backgroundElevated, t)!,
      glassSurface: Color.lerp(glassSurface, other.glassSurface, t)!,
      glassSurfaceStrong:
          Color.lerp(glassSurfaceStrong, other.glassSurfaceStrong, t)!,
      specularBorderStart:
          Color.lerp(specularBorderStart, other.specularBorderStart, t)!,
      specularBorderEnd:
          Color.lerp(specularBorderEnd, other.specularBorderEnd, t)!,
      primaryAccent: Color.lerp(primaryAccent, other.primaryAccent, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      accentButtonFill:
          Color.lerp(accentButtonFill, other.accentButtonFill, t)!,
      onAccentButton: Color.lerp(onAccentButton, other.onAccentButton, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      warningColor: Color.lerp(warningColor, other.warningColor, t)!,
      successColor: Color.lerp(successColor, other.successColor, t)!,
      chipSurface: Color.lerp(chipSurface, other.chipSurface, t)!,
    );
  }
}

/// Builds complete Material 3 themes for Obsidian Noir & Alabaster Silk.
class SillageTheme {
  SillageTheme._();

  static SillagePalette paletteOf(BuildContext context) {
    return Theme.of(context).extension<SillagePalette>() ??
        SillagePalette.obsidianNoir;
  }

  static ThemeData build({
    required bool isDark,
    required bool isArabic,
    bool enableGoogleFonts = true,
  }) {
    final palette =
        isDark ? SillagePalette.obsidianNoir : SillagePalette.alabasterSilk;
    final brightness = isDark ? Brightness.dark : Brightness.light;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.accentButtonFill,
      onPrimary: palette.onAccentButton,
      secondary: palette.primaryAccent,
      onSecondary: palette.onAccentButton,
      error: palette.warningColor,
      onError: isDark ? const Color(0xFF0B0A0E) : Colors.white,
      surface: palette.backgroundElevated,
      onSurface: palette.primaryText,
      surfaceContainerHighest: palette.glassSurfaceStrong,
      onSurfaceVariant: palette.secondaryText,
      outline: palette.specularBorderStart,
    );

    final textTheme = _buildTextTheme(
      palette: palette,
      isArabic: isArabic,
      enableGoogleFonts: enableGoogleFonts,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      textTheme: textTheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: palette.primaryText,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accentButtonFill,
          foregroundColor: palette.onAccentButton,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.accentText,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          side: BorderSide(color: palette.primaryAccent.withValues(alpha: 0.65)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.glassSurface,
        hintStyle: textTheme.bodyMedium?.copyWith(color: palette.secondaryText),
        labelStyle: textTheme.bodyMedium?.copyWith(color: palette.secondaryText),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: palette.specularBorderStart),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: palette.specularBorderStart),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: palette.primaryAccent, width: 1.5),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: palette.primaryAccent,
        inactiveTrackColor: palette.secondaryText.withValues(alpha: 0.28),
        thumbColor: palette.primaryAccent,
        overlayColor: palette.primaryAccent.withValues(alpha: 0.18),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.chipSurface,
        selectedColor: palette.primaryAccent.withValues(
          alpha: isDark ? 0.24 : 0.16,
        ),
        checkmarkColor: palette.accentText,
        side: BorderSide(color: palette.specularBorderStart),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        labelStyle: textTheme.labelMedium?.copyWith(color: palette.primaryText),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: palette.accentText,
          fontWeight: FontWeight.w700,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor:
            isDark ? const Color(0xFF1F1E26) : const Color(0xFF1D1A16),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: const Color(0xFFF6F3EC),
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.backgroundElevated,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.backgroundElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  static TextTheme _buildTextTheme({
    required SillagePalette palette,
    required bool isArabic,
    required bool enableGoogleFonts,
  }) {
    TextStyle displayStyle({
      required double size,
      required FontWeight weight,
      double? letterSpacing,
      double height = 1.25,
    }) {
      final base = TextStyle(
        fontSize: size,
        fontWeight: weight,
        color: palette.primaryText,
        letterSpacing: isArabic ? 0 : letterSpacing,
        height: height,
        fontFamilyFallback: const ['Georgia', 'Times New Roman', 'serif'],
      );
      if (!enableGoogleFonts) return base;
      try {
        return isArabic
            ? GoogleFonts.amiri(textStyle: base)
            : GoogleFonts.cormorantGaramond(textStyle: base);
      } catch (_) {
        return base;
      }
    }

    TextStyle bodyStyle({
      required double size,
      required FontWeight weight,
      Color? color,
      double height = 1.4,
    }) {
      final base = TextStyle(
        fontSize: size,
        fontWeight: weight,
        color: color ?? palette.primaryText,
        height: height,
        fontFamilyFallback: const ['Roboto', 'Helvetica Neue', 'sans-serif'],
      );
      if (!enableGoogleFonts) return base;
      try {
        return isArabic
            ? GoogleFonts.ibmPlexSansArabic(textStyle: base)
            : GoogleFonts.inter(textStyle: base);
      } catch (_) {
        return base;
      }
    }

    return TextTheme(
      displaySmall: displayStyle(size: 32, weight: FontWeight.w700, letterSpacing: 1.4),
      headlineMedium: displayStyle(size: 26, weight: FontWeight.w700, letterSpacing: 0.8),
      headlineSmall: displayStyle(size: 22, weight: FontWeight.w700, letterSpacing: 0.5),
      titleLarge: displayStyle(size: 20, weight: FontWeight.w700, letterSpacing: 0.3),
      titleMedium: bodyStyle(size: 16, weight: FontWeight.w600),
      titleSmall: bodyStyle(size: 14, weight: FontWeight.w600),
      bodyLarge: bodyStyle(size: 15, weight: FontWeight.w400),
      bodyMedium: bodyStyle(size: 14, weight: FontWeight.w400),
      bodySmall: bodyStyle(size: 12, weight: FontWeight.w400, color: palette.secondaryText),
      labelLarge: bodyStyle(size: 14, weight: FontWeight.w600),
      labelMedium: bodyStyle(size: 12, weight: FontWeight.w600),
      labelSmall: bodyStyle(size: 11, weight: FontWeight.w600, color: palette.secondaryText),
    );
  }
}
