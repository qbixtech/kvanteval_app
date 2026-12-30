import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import '../models/evaluation.dart';

/// Расширенная палитра приложения «Изумруд Q».
/// Доступна через [AppPalette.of] поверх стандартного [ColorScheme].
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.ink,
    required this.ink2,
    required this.outline,
    required this.outlineStrong,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.accent,
    required this.onAccent,
    required this.accentInk,
    required this.fabStart,
    required this.fabEnd,
    required this.heroStart,
    required this.heroMid,
    required this.heroEnd,
    required this.heroText,
    required this.warning,
    required this.success,
    required this.error,
    required this.onError,
    required this.info,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color surface2;
  final Color surface3;
  final Color ink;
  final Color ink2;
  final Color outline;
  final Color outlineStrong;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color accent;
  final Color onAccent;
  final Color accentInk;
  final Color fabStart;
  final Color fabEnd;
  final Color heroStart;
  final Color heroMid;
  final Color heroEnd;
  final Color heroText;
  final Color warning;
  final Color success;
  final Color error;
  final Color onError;
  final Color info;

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>()!;

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surface2: c(surface2, other.surface2),
      surface3: c(surface3, other.surface3),
      ink: c(ink, other.ink),
      ink2: c(ink2, other.ink2),
      outline: c(outline, other.outline),
      outlineStrong: c(outlineStrong, other.outlineStrong),
      primary: c(primary, other.primary),
      onPrimary: c(onPrimary, other.onPrimary),
      primaryContainer: c(primaryContainer, other.primaryContainer),
      onPrimaryContainer: c(onPrimaryContainer, other.onPrimaryContainer),
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      accentInk: c(accentInk, other.accentInk),
      fabStart: c(fabStart, other.fabStart),
      fabEnd: c(fabEnd, other.fabEnd),
      heroStart: c(heroStart, other.heroStart),
      heroMid: c(heroMid, other.heroMid),
      heroEnd: c(heroEnd, other.heroEnd),
      heroText: c(heroText, other.heroText),
      warning: c(warning, other.warning),
      success: c(success, other.success),
      error: c(error, other.error),
      onError: c(onError, other.onError),
      info: c(info, other.info),
    );
  }
}

class _AccentSpec {
  const _AccentSpec({
    required this.lightAccent,
    required this.darkAccent,
    required this.lightOnAccent,
    required this.darkOnAccent,
    required this.lightInk,
    required this.darkInk,
    required this.lightHero,
    required this.darkHero,
    required this.lightHeroText,
    required this.darkHeroText,
  });

  final Color lightAccent;
  final Color darkAccent;
  final Color lightOnAccent;
  final Color darkOnAccent;
  final Color lightInk;
  final Color darkInk;
  final List<Color> lightHero;
  final List<Color> darkHero;
  final Color lightHeroText;
  final Color darkHeroText;
}

/// Акцентные палитры привязаны к фирменным цветам «Кванториума»:
/// #00713C (изумруд), #213A8F/#1BAAE3 (бренд-синий), #A2C617 (лайм),
/// #E63312 (оранжево-красный).
const Map<AccentPalette, _AccentSpec> _accentSpecs = {
  AccentPalette.mint: _AccentSpec(
    lightAccent: Color(0xFF1FC98E),
    darkAccent: Color(0xFF35D9A6),
    lightOnAccent: Color(0xFF062A20),
    darkOnAccent: Color(0xFF062A20),
    lightInk: Color(0xFF077A55),
    darkInk: Color(0xFF7BF0C4),
    lightHero: [Color(0xFF062B1E), Color(0xFF00713C), Color(0xFF1FC98E)],
    darkHero: [Color(0xFF071C13), Color(0xFF095B3A), Color(0xFF2CD0AE)],
    lightHeroText: Color(0xFFF2FBF7),
    darkHeroText: Color(0xFFF2FBF7),
  ),
  AccentPalette.sky: _AccentSpec(
    lightAccent: Color(0xFF1BAAE3),
    darkAccent: Color(0xFF58C4F2),
    lightOnAccent: Color(0xFF05203A),
    darkOnAccent: Color(0xFF05203A),
    lightInk: Color(0xFF14689E),
    darkInk: Color(0xFF8FD8FF),
    lightHero: [Color(0xFF071C3A), Color(0xFF213A8F), Color(0xFF1BAAE3)],
    darkHero: [Color(0xFF081B38), Color(0xFF17306B), Color(0xFF2AA9E6)],
    lightHeroText: Color(0xFFF2FBF7),
    darkHeroText: Color(0xFFF2FBF7),
  ),
  AccentPalette.lime: _AccentSpec(
    lightAccent: Color(0xFFA2C617),
    darkAccent: Color(0xFFC6E04A),
    lightOnAccent: Color(0xFF1B2A03),
    darkOnAccent: Color(0xFF1B2A03),
    lightInk: Color(0xFF4E6B10),
    darkInk: Color(0xFFD7EF7A),
    lightHero: [Color(0xFF0F1A04), Color(0xFF4E6B10), Color(0xFF8FBB22)],
    darkHero: [Color(0xFF0C1401), Color(0xFF3E5309), Color(0xFFA2C617)],
    lightHeroText: Color(0xFFF4FBDD),
    darkHeroText: Color(0xFFF4FBDD),
  ),
  AccentPalette.orange: _AccentSpec(
    lightAccent: Color(0xFFE63312),
    darkAccent: Color(0xFFF04A22),
    lightOnAccent: Color(0xFFFFFFFF),
    darkOnAccent: Color(0xFFFFFFFF),
    lightInk: Color(0xFFB9290C),
    darkInk: Color(0xFFFF9A80),
    lightHero: [Color(0xFF311005), Color(0xFFA92A0D), Color(0xFFE63312)],
    darkHero: [Color(0xFF1E0803), Color(0xFF8F2208), Color(0xFFF04A22)],
    lightHeroText: Color(0xFFFFF4EE),
    darkHeroText: Color(0xFFFFF4EE),
  ),
};

class AppTheme {
  static final Map<String, ThemeData> _cache = {};

  static ThemeData light(AccentPalette accent) =>
      _get(Brightness.light, accent);

  static ThemeData dark(AccentPalette accent) => _get(Brightness.dark, accent);

  static ThemeData _get(Brightness brightness, AccentPalette accent) {
    final key = '${brightness.name}:${accent.name}';
    return _cache.putIfAbsent(key, () => _build(brightness, accent));
  }

  static ThemeData _build(Brightness brightness, AccentPalette accent) {
    final isDark = brightness == Brightness.dark;
    final spec = _accentSpecs[accent]!;
    final accentColor = isDark ? spec.darkAccent : spec.lightAccent;
    final onAccent = isDark ? spec.darkOnAccent : spec.lightOnAccent;
    final accentInk = isDark ? spec.darkInk : spec.lightInk;
    final hero = isDark ? spec.darkHero : spec.lightHero;
    final heroText = isDark ? spec.darkHeroText : spec.lightHeroText;

    final palette = AppPalette(
      isDark: isDark,
      background: isDark ? const Color(0xFF081C16) : const Color(0xFFF2FAF6),
      surface: isDark ? const Color(0xFF0F2A22) : const Color(0xFFFFFFFF),
      surface2: isDark ? const Color(0xFF16382E) : const Color(0xFFE8F5EF),
      surface3: isDark ? const Color(0xFF1E4739) : const Color(0xFFD9EEE3),
      ink: isDark ? const Color(0xFFEAF7F1) : const Color(0xFF0F2A22),
      ink2: isDark ? const Color(0xFFA9C6BA) : const Color(0xFF4E6A60),
      outline: isDark ? const Color(0xFF234839) : const Color(0xFFCFE6DA),
      outlineStrong: isDark ? const Color(0xFF356452) : const Color(0xFF9BC8B5),
      primary: isDark ? const Color(0xFF8FEBC8) : const Color(0xFF0F3B2E),
      onPrimary: isDark ? const Color(0xFF04241B) : const Color(0xFFFFFFFF),
      primaryContainer: isDark
          ? const Color(0xFF173F33)
          : const Color(0xFFD5F0E3),
      onPrimaryContainer: isDark
          ? const Color(0xFFD5F0E3)
          : const Color(0xFF0F3B2E),
      accent: accentColor,
      onAccent: onAccent,
      accentInk: accentInk,
      fabStart: Color.lerp(accentColor, Colors.white, 0.22)!,
      fabEnd: Color.lerp(accentColor, Colors.black, 0.10)!,
      heroStart: hero[0],
      heroMid: hero[1],
      heroEnd: hero[2],
      heroText: heroText,
      warning: isDark ? const Color(0xFFF5C051) : const Color(0xFFE39A12),
      success: isDark ? const Color(0xFF3DD68C) : const Color(0xFF1E9E5F),
      error: isDark ? const Color(0xFFFF6B61) : const Color(0xFFD9433B),
      onError: isDark ? const Color(0xFF2A0906) : const Color(0xFFFFFFFF),
      info: isDark ? const Color(0xFF6FA8FF) : const Color(0xFF2F80ED),
    );

    final scheme =
        ColorScheme.fromSeed(
          seedColor: accentColor,
          brightness: brightness,
        ).copyWith(
          primary: palette.primary,
          onPrimary: palette.onPrimary,
          secondary: palette.accent,
          onSecondary: palette.onAccent,
          error: palette.error,
          onError: palette.onError,
          surface: palette.surface,
          onSurface: palette.ink,
          onSurfaceVariant: palette.ink2,
          outline: palette.outline,
          outlineVariant: palette.outline,
          primaryContainer: palette.primaryContainer,
          onPrimaryContainer: palette.onPrimaryContainer,
          surfaceContainerHighest: palette.surface2,
          surfaceContainerHigh: palette.surface2,
          surfaceContainer: palette.surface,
          surfaceContainerLow: palette.surface,
          surfaceContainerLowest: palette.background,
          surfaceTint: Colors.transparent,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Roboto',
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      visualDensity: VisualDensity.standard,
      extensions: [palette],
    );

    final textTheme = base.textTheme
        .copyWith(
          displayLarge: const TextStyle(
            fontSize: 34,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
          displayMedium: const TextStyle(
            fontSize: 28,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
          headlineLarge: const TextStyle(
            fontSize: 28,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
          headlineMedium: const TextStyle(
            fontSize: 24,
            height: 1.18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
          headlineSmall: const TextStyle(
            fontSize: 20,
            height: 1.2,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
          titleLarge: const TextStyle(
            fontSize: 20,
            height: 1.22,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: const TextStyle(
            fontSize: 16,
            height: 1.25,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: const TextStyle(
            fontSize: 14,
            height: 1.25,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: const TextStyle(
            fontSize: 15,
            height: 1.45,
            fontWeight: FontWeight.w400,
          ),
          bodyMedium: const TextStyle(
            fontSize: 14,
            height: 1.4,
            fontWeight: FontWeight.w400,
          ),
          bodySmall: const TextStyle(
            fontSize: 12.5,
            height: 1.4,
            fontWeight: FontWeight.w400,
          ),
          labelLarge: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
          labelMedium: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
          labelSmall: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        )
        .apply(bodyColor: palette.ink, displayColor: palette.ink);

    return base.copyWith(
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface2,
        hintStyle: TextStyle(color: palette.ink2, fontWeight: FontWeight.w500),
        labelStyle: TextStyle(color: palette.ink2, fontWeight: FontWeight.w600),
        floatingLabelStyle: TextStyle(
          color: palette.accentInk,
          fontWeight: FontWeight.w700,
        ),
        prefixIconColor: palette.ink2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.accent, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.error, width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? const Color(0xFFEAF7F1)
            : const Color(0xFF0F2A22),
        contentTextStyle: TextStyle(
          color: isDark ? const Color(0xFF0F2A22) : const Color(0xFFEAF7F1),
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      dividerTheme: DividerThemeData(
        color: palette.outline,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: palette.accent),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.accent,
        selectionColor: palette.accent.withValues(alpha: 0.28),
      ),
    );
  }
}

Color gradeColor(Grade grade, AppPalette palette) => switch (grade.tone) {
  GradeTone.beginner => palette.warning,
  GradeTone.basic => const Color(0xFFA7BF3A),
  GradeTone.advanced => palette.success,
  GradeTone.expert => palette.accent,
};

Color scoreSegmentColor(int score, AppPalette palette) => switch (score) {
  1 => palette.error,
  2 => palette.warning,
  3 => const Color(0xFF5DBB63),
  4 => palette.accent,
  _ => palette.outlineStrong,
};

List<BoxShadow> appCardShadow(AppPalette palette) {
  if (palette.isDark) return const [];
  return const [
    BoxShadow(color: Color(0x140A382A), blurRadius: 18, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x0A0A382A), blurRadius: 4, offset: Offset(0, 1)),
  ];
}

List<BoxShadow> appHeroShadow(AppPalette palette) {
  if (palette.isDark) return const [];
  return [
    BoxShadow(
      color: palette.heroMid.withValues(alpha: 0.28),
      blurRadius: 26,
      offset: const Offset(0, 12),
    ),
  ];
}
