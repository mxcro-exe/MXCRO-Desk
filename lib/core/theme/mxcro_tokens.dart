import 'package:material_ui/material_ui.dart';

/// Locked design tokens adhering strictly to Apple cool-titanium neutrals +
/// single Electric Cobalt (#0A84FF) accent (no pure #000000, no AI purple glows).
@immutable
class MxcroColors {
  const MxcroColors._();

  // Locked Single Accent (Apple Electric Cobalt)
  static const Color accent = Color(0xFF0A84FF);
  static const Color accentBright = Color(0xFF4DA3FF);
  static const Color accentMutedDark = Color(0x260A84FF);
  static const Color accentMutedLight = Color(0x1A0A84FF);

  // Semantic Status Tokens
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);

  // Dark Mode (OLED Off-Black + Cool Titanium Slate)
  static const Color darkCanvas = Color(0xFF0A0A0D);
  static const Color darkBezelOuter = Color(0xFF101116);
  static const Color darkSurface = Color(0xFF14161D);
  static const Color darkSurfaceElevated = Color(0xFF1B1E27);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);
  static const Color darkOuterBorder = Color(0x1EFFFFFF);
  static const Color darkInnerBorder = Color(0x14FFFFFF);
  static const Color darkSpecularHighlight = Color(0x2EFFFFFF);

  // Light Mode (Apple System Off-White + Machined Aluminum)
  static const Color lightCanvas = Color(0xFFF6F6F8);
  static const Color lightBezelOuter = Color(0xFFECEEF2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFFAFAFC);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF64748B);
  static const Color lightOuterBorder = Color(0x140F172A);
  static const Color lightInnerBorder = Color(0x0D0F172A);
  static const Color lightSpecularHighlight = Color(0xD9FFFFFF);
}

/// Consistent squircle radius & spacing scale (Double-Bezel concentric geometry).
@immutable
class MxcroMetrics {
  const MxcroMetrics._();

  static const double bezelOuterRadius = 24.0;
  static const double bezelInset = 4.0;
  static const double bezelInnerRadius = 20.0;

  static const double compactOuterRadius = 18.0;
  static const double compactInnerRadius = 14.0;

  static const double pillRadius = 999.0;

  static const double spaceXs = 6.0;
  static const double spaceSm = 10.0;
  static const double spaceMd = 16.0;
  static const double spaceLg = 24.0;
  static const double spaceXl = 36.0;

  static const double mobileBreakpoint = 768.0;
  static const double desktopWideBreakpoint = 1140.0;
}

/// Theme extension carrying surface and border tokens into any widget subtree.
@immutable
class MxcroThemeTokens extends ThemeExtension<MxcroThemeTokens> {
  const MxcroThemeTokens({
    required this.canvas,
    required this.bezelOuter,
    required this.surface,
    required this.surfaceElevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.outerBorder,
    required this.innerBorder,
    required this.specularHighlight,
    required this.accent,
    required this.accentMuted,
    required this.glassTint,
    required this.ambientShadow,
    required this.isDark,
  });

  factory MxcroThemeTokens.dark() => const MxcroThemeTokens(
        canvas: MxcroColors.darkCanvas,
        bezelOuter: MxcroColors.darkBezelOuter,
        surface: MxcroColors.darkSurface,
        surfaceElevated: MxcroColors.darkSurfaceElevated,
        textPrimary: MxcroColors.darkTextPrimary,
        textSecondary: MxcroColors.darkTextSecondary,
        textMuted: MxcroColors.darkTextMuted,
        outerBorder: MxcroColors.darkOuterBorder,
        innerBorder: MxcroColors.darkInnerBorder,
        specularHighlight: MxcroColors.darkSpecularHighlight,
        accent: MxcroColors.accent,
        accentMuted: MxcroColors.accentMutedDark,
        glassTint: Color(0xB814161D),
        ambientShadow: Color(0x52000000),
        isDark: true,
      );

  factory MxcroThemeTokens.light() => const MxcroThemeTokens(
        canvas: MxcroColors.lightCanvas,
        bezelOuter: MxcroColors.lightBezelOuter,
        surface: MxcroColors.lightSurface,
        surfaceElevated: MxcroColors.lightSurfaceElevated,
        textPrimary: MxcroColors.lightTextPrimary,
        textSecondary: MxcroColors.lightTextSecondary,
        textMuted: MxcroColors.lightTextMuted,
        outerBorder: MxcroColors.lightOuterBorder,
        innerBorder: MxcroColors.lightInnerBorder,
        specularHighlight: MxcroColors.lightSpecularHighlight,
        accent: MxcroColors.accent,
        accentMuted: MxcroColors.accentMutedLight,
        glassTint: Color(0xCCFFFFFF),
        ambientShadow: Color(0x120F172A),
        isDark: false,
      );

  final Color canvas;
  final Color bezelOuter;
  final Color surface;
  final Color surfaceElevated;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color outerBorder;
  final Color innerBorder;
  final Color specularHighlight;
  final Color accent;
  final Color accentMuted;
  final Color glassTint;
  final Color ambientShadow;
  final bool isDark;

  @override
  MxcroThemeTokens copyWith({
    Color? canvas,
    Color? bezelOuter,
    Color? surface,
    Color? surfaceElevated,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? outerBorder,
    Color? innerBorder,
    Color? specularHighlight,
    Color? accent,
    Color? accentMuted,
    Color? glassTint,
    Color? ambientShadow,
    bool? isDark,
  }) {
    return MxcroThemeTokens(
      canvas: canvas ?? this.canvas,
      bezelOuter: bezelOuter ?? this.bezelOuter,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      outerBorder: outerBorder ?? this.outerBorder,
      innerBorder: innerBorder ?? this.innerBorder,
      specularHighlight: specularHighlight ?? this.specularHighlight,
      accent: accent ?? this.accent,
      accentMuted: accentMuted ?? this.accentMuted,
      glassTint: glassTint ?? this.glassTint,
      ambientShadow: ambientShadow ?? this.ambientShadow,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  MxcroThemeTokens lerp(ThemeExtension<MxcroThemeTokens>? other, double t) {
    if (other is! MxcroThemeTokens) return this;
    return MxcroThemeTokens(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      bezelOuter: Color.lerp(bezelOuter, other.bezelOuter, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      outerBorder: Color.lerp(outerBorder, other.outerBorder, t)!,
      innerBorder: Color.lerp(innerBorder, other.innerBorder, t)!,
      specularHighlight:
          Color.lerp(specularHighlight, other.specularHighlight, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentMuted: Color.lerp(accentMuted, other.accentMuted, t)!,
      glassTint: Color.lerp(glassTint, other.glassTint, t)!,
      ambientShadow: Color.lerp(ambientShadow, other.ambientShadow, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension MxcroThemeContext on BuildContext {
  MxcroThemeTokens get tokens =>
      Theme.of(this).extension<MxcroThemeTokens>() ?? MxcroThemeTokens.dark();
}
