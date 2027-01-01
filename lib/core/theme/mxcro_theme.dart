import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/local_prefs.dart';
import 'mxcro_tokens.dart';

/// User-selectable theme override persisted locally via LocalPrefs.
enum MxcroThemePreference { system, dark, light }

class ThemeModeController extends Notifier<MxcroThemePreference> {
  static const _prefKey = 'theme_preference';

  @override
  MxcroThemePreference build() {
    final saved = LocalPrefs.instance.read<String>(_prefKey);
    return MxcroThemePreference.values
            .where((e) => e.name == saved)
            .firstOrNull ??
        MxcroThemePreference.dark;
  }

  void setPreference(MxcroThemePreference pref) {
    state = pref;
    LocalPrefs.instance.write(_prefKey, pref.name);
  }

  void cycle() {
    switch (state) {
      case MxcroThemePreference.dark:
        setPreference(MxcroThemePreference.light);
      case MxcroThemePreference.light:
        setPreference(MxcroThemePreference.system);
      case MxcroThemePreference.system:
        setPreference(MxcroThemePreference.dark);
    }
  }
}

final themePreferenceProvider =
    NotifierProvider<ThemeModeController, MxcroThemePreference>(
  ThemeModeController.new,
);

/// Typography helpers enforcing Plus Jakarta Sans + Noto Sans Tamil fallback
/// with generous line height so Tamil vowel diacritics never clip.
abstract final class MxcroTypography {
  static const String sansFamily = 'PlusJakartaSans';
  static const String tamilFallback = 'NotoSansTamil';
  static const String monoFamily = 'JetBrainsMono';

  static const List<String> sansFallbacks = [tamilFallback];

  static TextStyle mono({
    required Color color,
    double fontSize = 12.5,
    FontWeight fontWeight = FontWeight.w500,
    double height = 1.45,
    bool tabular = true,
  }) {
    return TextStyle(
      fontFamily: monoFamily,
      fontFamilyFallback: sansFallbacks,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      color: color,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
  }

  static TextTheme buildTextTheme(MxcroThemeTokens t) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallbacks,
        fontSize: 30,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
        height: 1.35,
        color: t.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallbacks,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.45,
        height: 1.38,
        color: t.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallbacks,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        height: 1.45,
        color: t.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallbacks,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
        height: 1.48,
        color: t.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallbacks,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.56,
        color: t.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallbacks,
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: t.textSecondary,
      ),
      labelLarge: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallbacks,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.4,
        color: t.textPrimary,
      ),
      labelMedium: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallbacks,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: t.textSecondary,
      ),
      labelSmall: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallbacks,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.35,
        height: 1.4,
        color: t.textMuted,
      ),
    );
  }
}

abstract final class MxcroTheme {
  static ThemeData dark() => _build(Brightness.dark, MxcroThemeTokens.dark());
  static ThemeData light() =>
      _build(Brightness.light, MxcroThemeTokens.light());

  static ThemeData _build(Brightness brightness, MxcroThemeTokens tokens) {
    final textTheme = MxcroTypography.buildTextTheme(tokens);
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: MxcroTypography.sansFamily,
      fontFamilyFallback: MxcroTypography.sansFallbacks,
      scaffoldBackgroundColor: tokens.canvas,
      canvasColor: tokens.canvas,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: tokens.accent,
        onPrimary: Colors.white,
        secondary: MxcroColors.accentBright,
        onSecondary: Colors.white,
        error: MxcroColors.danger,
        onError: Colors.white,
        surface: tokens.surface,
        onSurface: tokens.textPrimary,
        outline: tokens.outerBorder,
        surfaceContainerHighest: tokens.surfaceElevated,
      ),
      textTheme: textTheme,
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: tokens.accent,
        scaffoldBackgroundColor: tokens.canvas,
        barBackgroundColor: tokens.glassTint,
      ),
      dividerTheme: DividerThemeData(
        color: tokens.innerBorder,
        thickness: 1,
        space: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.accent;
          return isDark ? const Color(0xFF262934) : const Color(0xFFD5D8E0);
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      extensions: [tokens],
    );
  }
}
