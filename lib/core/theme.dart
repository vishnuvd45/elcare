import 'package:flutter/material.dart';

// ─── Design system ───────────────────────────────────────────────
class S {
  S._();

  // Palette
  static const navy = Color(0xFF0A2540);
  static const indigo = Color(0xFF635BFF);
  static const cyan = Color(0xFF00D4FF);
  static const green = Color(0xFF00C48C);
  static const amber = Color(0xFFFFA726);
  static const red = Color(0xFFFF5252);
  static const orange = Color(0xFFFF6B35);

  // Gradients
  static const heroGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A2540), Color(0xFF1B3A5C), Color(0xFF2D5F8A)],
  );

  static const primaryGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF635BFF), Color(0xFF7C6BFF)],
  );

  static const accentGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00D4FF), Color(0xFF00B4D8)],
  );

  static const successGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00C48C), Color(0xFF00A878)],
  );

  static const dangerGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF5252), Color(0xFFFF1744)],
  );

  // Radii
  static final r12 = BorderRadius.circular(12);
  static final r16 = BorderRadius.circular(16);
  static final r20 = BorderRadius.circular(20);
  static final r24 = BorderRadius.circular(24);

  // Semantic colours
  static bool isDark(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark;

  static Color bg(BuildContext c) =>
      isDark(c) ? const Color(0xFF0D1117) : const Color(0xFFF7F8FA);

  static Color surface(BuildContext c) =>
      isDark(c) ? const Color(0xFF161B22) : Colors.white;

  static Color surfaceSoft(BuildContext c) =>
      isDark(c) ? const Color(0xFF1C2128) : const Color(0xFFF3F4F6);

  static Color border(BuildContext c) =>
      isDark(c) ? Colors.white.withOpacity(0.06) : const Color(0xFFE5E7EB);

  static Color divider(BuildContext c) =>
      isDark(c) ? Colors.white.withOpacity(0.04) : const Color(0xFFF0F0F0);

  static Color textPrimary(BuildContext c) =>
      isDark(c) ? Colors.white : const Color(0xFF0F172A);

  static Color textSecondary(BuildContext c) =>
      isDark(c) ? const Color(0xFF8B949E) : const Color(0xFF64748B);

  static Color textTertiary(BuildContext c) =>
      isDark(c) ? const Color(0xFF6E7681) : const Color(0xFF94A3B8);

  // Text styles
  static TextStyle h1(BuildContext c) => TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: textPrimary(c),
        letterSpacing: -0.5,
        height: 1.2,
      );

  static TextStyle h2(BuildContext c) => TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: textPrimary(c),
        letterSpacing: -0.3,
      );

  static TextStyle h3(BuildContext c) => TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: textPrimary(c),
      );

  static TextStyle body1(BuildContext c) => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: textPrimary(c),
        height: 1.5,
      );

  static TextStyle body2(BuildContext c) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textSecondary(c),
        height: 1.55,
      );

  static TextStyle caption(BuildContext c) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: textTertiary(c),
      );

  // Shadows
  static List<BoxShadow> shadowSm(BuildContext c) => [
        BoxShadow(
          color: isDark(c) ? Colors.black26 : Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> shadowMd(BuildContext c) => [
        BoxShadow(
          color: isDark(c) ? Colors.black38 : Colors.black.withOpacity(0.08),
          blurRadius: 20,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> glowPrimary() => [
        BoxShadow(
          color: indigo.withOpacity(0.35),
          blurRadius: 20,
          offset: const Offset(0, 4),
        ),
      ];
}

// ─── Theme controller (InheritedWidget) ──────────────────────────
class ThemeController extends InheritedWidget {
  final bool isDark;
  final VoidCallback toggle;

  const ThemeController({
    super.key,
    required this.isDark,
    required this.toggle,
    required super.child,
  });

  static ThemeController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeController>()!;

  @override
  bool updateShouldNotify(ThemeController oldWidget) =>
      isDark != oldWidget.isDark;
}

// ─── App theme data ──────────────────────────────────────────────
class AppTheme {
  static ThemeData light() => ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        fontFamily: 'SF Pro Display',
        useMaterial3: true,
        colorSchemeSeed: S.indigo,
      );

  static ThemeData dark() => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        fontFamily: 'SF Pro Display',
        useMaterial3: true,
        colorSchemeSeed: S.indigo,
      );
}
