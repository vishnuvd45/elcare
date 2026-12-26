import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const ElCarePremiumApp());
}

class ElCarePremiumApp extends StatefulWidget {
  const ElCarePremiumApp({super.key});

  @override
  State<ElCarePremiumApp> createState() => _ElCarePremiumAppState();
}

class _ElCarePremiumAppState extends State<ElCarePremiumApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ThemeController(
      toggleTheme: _toggleTheme,
      themeMode: _themeMode,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ElCare Premium',
        themeMode: _themeMode,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: const SplashGate(),
      ),
    );
  }
}

class ThemeController extends InheritedWidget {
  final VoidCallback toggleTheme;
  final ThemeMode themeMode;

  const ThemeController({
    super.key,
    required this.toggleTheme,
    required this.themeMode,
    required super.child,
  });

  static ThemeController of(BuildContext context) {
    final result =
        context.dependOnInheritedWidgetOfExactType<ThemeController>();
    assert(result != null, 'No ThemeController found in context');
    return result!;
  }

  @override
  bool updateShouldNotify(covariant ThemeController oldWidget) {
    return oldWidget.themeMode != themeMode;
  }
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: S.bgLight,
        colorScheme: ColorScheme.fromSeed(
          seedColor: S.indigo,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: S.bgDark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: S.indigo,
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
      );
}

class S {
  static const bgLight = Color(0xFFF6F9FC);
  static const bgDark = Color(0xFF08111E);

  static const surfaceLight = Colors.white;
  static const surfaceDark = Color(0xFF0E1A2B);

  static const surfaceSoftLight = Color(0xFFF8FBFF);
  static const surfaceSoftDark = Color(0xFF102033);

  static const borderLight = Color(0xFFE6ECF3);
  static const borderDark = Color(0xFF1D324B);

  static const dividerLight = Color(0xFFF0F4F8);
  static const dividerDark = Color(0xFF17304A);

  static const navy = Color(0xFF0A2540);
  static const indigo = Color(0xFF635BFF);
  static const cyan = Color(0xFF12B5FF);
  static const green = Color(0xFF16A34A);
  static const amber = Color(0xFFF59E0B);
  static const red = Color(0xFFEF4444);
  static const orange = Color(0xFFFF7A59);

  static const heroGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF091E38),
      Color(0xFF123256),
      Color(0xFF635BFF),
    ],
  );

  static const primaryGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF635BFF), Color(0xFF7A73FF)],
  );

  static const accentGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF12B5FF), Color(0xFF635BFF)],
  );

  static const successGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF22C55E), Color(0xFF10B981)],
  );

  static const dangerGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF7A59), Color(0xFFEF4444)],
  );

  static const r12 = 12.0;
  static const r16 = 16.0;
  static const r20 = 20.0;
  static const r24 = 24.0;
  static const r28 = 28.0;

  static TextStyle h1(BuildContext context) => TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        height: 1.08,
        letterSpacing: -1,
        color: isDark(context) ? Colors.white : const Color(0xFF0A2540),
      );

  static TextStyle h2(BuildContext context) => TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -0.6,
        color: isDark(context) ? Colors.white : const Color(0xFF0A2540),
      );

  static TextStyle h3(BuildContext context) => TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.3,
        color: isDark(context) ? Colors.white : const Color(0xFF0A2540),
      );

  static TextStyle body1(BuildContext context) => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: isDark(context)
            ? const Color(0xFFB7C7D8)
            : const Color(0xFF425466),
      );

  static TextStyle body2(BuildContext context) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: isDark(context)
            ? const Color(0xFFA3B4C6)
            : const Color(0xFF425466),
      );

  static TextStyle caption(BuildContext context) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: isDark(context)
            ? const Color(0xFF8DA4BA)
            : const Color(0xFF98A2B3),
      );

  static Color surface(BuildContext context) =>
      isDark(context) ? surfaceDark : surfaceLight;

  static Color surfaceSoft(BuildContext context) =>
      isDark(context) ? surfaceSoftDark : surfaceSoftLight;

  static Color border(BuildContext context) =>
      isDark(context) ? borderDark : borderLight;

  static Color divider(BuildContext context) =>
      isDark(context) ? dividerDark : dividerLight;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? Colors.white : const Color(0xFF0A2540);

  static Color textSecondary(BuildContext context) => isDark(context)
      ? const Color(0xFFA8B7C7)
      : const Color(0xFF425466);

  static Color textTertiary(BuildContext context) => isDark(context)
      ? const Color(0xFF7E93A8)
      : const Color(0xFF98A2B3);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static List<BoxShadow> shadowSm(BuildContext context) => [
        BoxShadow(
          color: (isDark(context) ? Colors.black : navy).withOpacity(0.10),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> shadowMd(BuildContext context) => [
        BoxShadow(
          color: (isDark(context) ? Colors.black : navy).withOpacity(0.16),
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> glowPrimary() => [
        BoxShadow(
          color: indigo.withOpacity(0.20),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _goNext = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )..forward();

    Future.delayed(const Duration(milliseconds: 2100), () {
      if (mounted) {
        setState(() => _goNext = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_goNext) return const LoginScreen();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: S.heroGrad),
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -60,
              child: _GlowCircle(
                size: 220,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -50,
              child: _GlowCircle(
                size: 260,
                color: S.cyan.withOpacity(0.10),
              ),
            ),
            Center(
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _controller,
                  curve: Curves.easeOut,
                ),
                child: ScaleTransition(
                  scale: Tween(begin: 0.92, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _controller,
                      curve: Curves.easeOutBack,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.18),
                          ),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: Colors.white,
                          size: 46,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'ElCare',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Premium care, beautifully organized',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.72),
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 34),
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscure = true;
  final _email = TextEditingController(text: 'margaret@example.com');
  final _password = TextEditingController(text: '123456');

  @override
  Widget build(BuildContext context) {
    final isDark = S.isDark(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: S.heroGrad),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FadeSlideIn(
                  child: Column(
                    children: [
                      Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.18),
                          ),
                        ),
                        child: const Icon(
                          Icons.health_and_safety_rounded,
                          color: Colors.white,
                          size: 38,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Welcome back',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sign in to access your premium care dashboard',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.68),
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              FadeSlideIn(
                delay: 120,
                child: Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.white.withOpacity(0.98),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.14),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.14),
                        blurRadius: 34,
                        offset: const Offset(0, 16),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      PremiumInput(
                        controller: _email,
                        label: 'Email',
                        hint: 'you@example.com',
                        icon: Icons.email_outlined,
                      ),
                      const SizedBox(height: 14),
                      PremiumInput(
                        controller: _password,
                        label: 'Password',
                        hint: 'Enter password',
                        icon: Icons.lock_outline_rounded,
                        obscureText: _obscure,
                        suffix: IconButton(
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      GradientButton(
                        label: 'Sign in',
                        icon: Icons.arrow_forward_rounded,
                        onTap: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const MainShell(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {},
                        child: Text(
                          'Forgot password?',
                          style: TextStyle(color: S.indigo),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  'Protected with premium-grade experience design',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.52),
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PremiumInput extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final Widget? suffix;

  const PremiumInput({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final fill = S.isDark(context)
        ? Colors.white.withOpacity(0.06)
        : const Color(0xFFF7FAFD);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: S.body2(context).copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          style: TextStyle(color: S.textPrimary(context)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: S.textTertiary(context)),
            prefixIcon: Icon(icon, size: 20, color: S.textTertiary(context)),
            suffixIcon: suffix,
            filled: true,
            fillColor: fill,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: S.border(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: S.indigo, width: 1.8),
            ),
          ),
        ),
      ],
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = const [
    HomeScreen(),
    ChatScreen(),
    HealthScreen(),
    RemindersScreen(),
    SOSScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: S.surface(context).withOpacity(0.96),
          border: Border(top: BorderSide(color: S.border(context))),
          boxShadow: S.shadowSm(context),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: _NavTab(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    active: _index == 0,
                    onTap: () => setState(() => _index = 0),
                  ),
                ),
                Expanded(
                  child: _NavTab(
                    icon: Icons.chat_bubble_rounded,
                    label: 'Chat',
                    active: _index == 1,
                    onTap: () => setState(() => _index = 1),
                  ),
                ),
                Expanded(
                  child: _NavTab(
                    icon: Icons.favorite_rounded,
                    label: 'Health',
                    active: _index == 2,
                    onTap: () => setState(() => _index = 2),
                  ),
                ),
                Expanded(
                  child: _NavTab(
                    icon: Icons.notifications_rounded,
                    label: 'Alerts',
                    active: _index == 3,
                    onTap: () => setState(() => _index = 3),
                  ),
                ),
                Expanded(
                  child: _SosNavTab(
                    active: _index == 4,
                    onTap: () => setState(() => _index = 4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavTab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: active
              ? (S.isDark(context)
                  ? S.indigo.withOpacity(0.16)
                  : const Color(0xFFF1F3FF))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 21, color: active ? S.indigo : S.textTertiary(context)),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? S.indigo : S.textTertiary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SosNavTab extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;

  const _SosNavTab({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: active ? S.dangerGrad : null,
              color: active ? null : S.red.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: S.red.withOpacity(0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : [],
            ),
            child: Icon(
              Icons.sos_rounded,
              size: 20,
              color: active ? Colors.white : S.red,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'SOS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: active ? S.red : S.textTertiary(context),
            ),
          ),
        ],
      ),
    );
  }
}

class PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final bool tinted;
  final bool elevated;

  const PremiumCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.tinted = false,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tinted ? S.surfaceSoft(context) : S.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: S.border(context)),
        boxShadow: elevated ? S.shadowMd(context) : S.shadowSm(context),
      ),
      child: child,
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: S.caption(context).copyWith(color: S.indigo),
              ),
              const SizedBox(height: 8),
              Text(title, style: S.h2(context)),
              const SizedBox(height: 6),
              Text(subtitle, style: S.body2(context)),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class GlassBadge extends StatelessWidget {
  final String text;
  final IconData icon;

  const GlassBadge({
    super.key,
    required this.text,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int delay;
  final double offsetY;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = 0,
    this.offsetY = 22,
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<double> _offset;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _offset = Tween<double>(begin: widget.offsetY, end: 0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Opacity(
        opacity: _opacity.value,
        child: Transform.translate(
          offset: Offset(0, _offset.value),
          child: widget.child,
        ),
      ),
    );
  }
}

class FeatureCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final LinearGradient gradient;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
  });

  @override
  State<FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<FeatureCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1,
        duration: const Duration(milliseconds: 140),
        child: PremiumCard(
          elevated: true,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: widget.gradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(widget.icon, color: Colors.white, size: 22),
              ),
              const SizedBox(height: 16),
              Text(widget.title, style: S.h3(context)),
              const SizedBox(height: 6),
              Text(
                widget.subtitle,
                style: S.body2(context),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatsCard extends StatefulWidget {
  final String label;
  final int targetValue;
  final String suffix;
  final LinearGradient? gradient;
  final bool highlighted;

  const StatsCard({
    super.key,
    required this.label,
    required this.targetValue,
    this.suffix = '',
    this.gradient,
    this.highlighted = false,
  });

  @override
  State<StatsCard> createState() => _StatsCardState();
}

class _StatsCardState extends State<StatsCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: widget.highlighted ? (widget.gradient ?? S.primaryGrad) : null,
        color: widget.highlighted ? null : S.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: widget.highlighted ? null : Border.all(color: S.border(context)),
        boxShadow:
            widget.highlighted ? S.shadowMd(context) : S.shadowSm(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label.toUpperCase(),
            style: S.caption(context).copyWith(
              color: widget.highlighted
                  ? Colors.white70
                  : S.textTertiary(context),
            ),
          ),
          const SizedBox(height: 14),
          AnimatedBuilder(
            animation: _anim,
            builder: (_, __) {
              final value = (_anim.value * widget.targetValue).toInt();
              return Text(
                '$value${widget.suffix}',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  letterSpacing: -1,
                  color: widget.highlighted
                      ? Colors.white
                      : S.textPrimary(context),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class GradientButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  const GradientButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 54,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: S.primaryGrad,
            borderRadius: BorderRadius.circular(16),
            boxShadow: _pressed ? [] : S.glowPrimary(),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: Colors.white, size: 18),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting =
        hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(gradient: S.heroGrad),
              child: Stack(
                children: [
                  Positioned(
                    top: -40,
                    right: -30,
                    child: _GlowCircle(
                      size: 160,
                      color: Colors.white.withOpacity(0.06),
                    ),
                  ),
                  Positioned(
                    bottom: -60,
                    left: -30,
                    child: _GlowCircle(
                      size: 180,
                      color: S.cyan.withOpacity(0.08),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 34),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FadeSlideIn(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        greeting,
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.68),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        'Margaret',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 34,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.8,
                                          height: 1.05,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    _HeroIconButton(
                                      icon: Icons.tune_rounded,
                                      onTap: () => _showSettingsSheet(context),
                                    ),
                                    const SizedBox(width: 10),
                                    const _HeroIconButton(
                                      icon: Icons.notifications_none_rounded,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          FadeSlideIn(
                            delay: 100,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.14),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Today’s care summary',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'You’re on track. Medications, hydration, and vital checks are all progressing well today.',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      height: 1.35,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  SizedBox(height: 18),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      GlassBadge(
                                        text: '3 reminders',
                                        icon: Icons.medication_rounded,
                                      ),
                                      GlassBadge(
                                        text: 'Heart normal',
                                        icon: Icons.favorite_rounded,
                                      ),
                                      GlassBadge(
                                        text: 'Hydration 3/5',
                                        icon: Icons.water_drop_rounded,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -16),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                  child: Column(
                    children: [
                      SectionHeader(
                        eyebrow: 'Quick actions',
                        title: 'Everything in one place',
                        subtitle:
                            'Your most important care tools, organized and easy to reach.',
                        trailing: TextButton(
                          onPressed: () {},
                          child: const Text('See all'),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: const [
                          Expanded(
                            child: FeatureCard(
                              icon: Icons.medication_rounded,
                              title: 'Medications',
                              subtitle: '2 pending today',
                              gradient: S.primaryGrad,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: FeatureCard(
                              icon: Icons.favorite_rounded,
                              title: 'Health',
                              subtitle: 'Vitals stable',
                              gradient: S.successGrad,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: const [
                          Expanded(
                            child: FeatureCard(
                              icon: Icons.chat_bubble_rounded,
                              title: 'AI Chat',
                              subtitle: 'Talk to ElCare',
                              gradient: S.accentGrad,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: FeatureCard(
                              icon: Icons.calendar_month_rounded,
                              title: 'Visits',
                              subtitle: 'Dr. Chen on Tuesday',
                              gradient: S.dangerGrad,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      SectionHeader(
                        eyebrow: 'Today',
                        title: 'Progress overview',
                        subtitle:
                            'A quick view of movement, hydration, recovery, and daily trends.',
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: S.surfaceSoft(context),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: S.border(context)),
                          ),
                          child: Text(
                            'Live',
                            style: S.caption(context).copyWith(color: S.green),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: const [
                          Expanded(
                            child: StatsCard(
                              label: 'Steps',
                              targetValue: 2240,
                              highlighted: true,
                              gradient: S.primaryGrad,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: StatsCard(
                              label: 'Hydration',
                              targetValue: 3,
                              suffix: '/5',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      PremiumCard(
                        child: Column(
                          children: const [
                            _ProgressRow(
                              emoji: '💧',
                              title: 'Hydration',
                              value: '3/5 glasses',
                              progress: 0.60,
                              color: S.indigo,
                            ),
                            SizedBox(height: 18),
                            _ProgressRow(
                              emoji: '🚶',
                              title: 'Steps',
                              value: '2,240',
                              progress: 0.45,
                              color: S.cyan,
                            ),
                            SizedBox(height: 18),
                            _ProgressRow(
                              emoji: '😴',
                              title: 'Sleep',
                              value: '7.2 hrs',
                              progress: 0.82,
                              color: S.green,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const PremiumCard(
                        elevated: true,
                        child: _WeeklyActivityChart(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: const [
                          Expanded(
                            child: PremiumCard(
                              child: _RingMetric(
                                title: 'Heart rate',
                                value: '72',
                                suffix: 'bpm',
                                progress: 0.72,
                                color: S.indigo,
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: PremiumCard(
                              child: _RingMetric(
                                title: 'Oxygen',
                                value: '97',
                                suffix: '%',
                                progress: 0.97,
                                color: S.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      PremiumCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Today’s timeline', style: S.h3(context)),
                            const SizedBox(height: 16),
                            const _TimelineTile(
                              time: '08:00 AM',
                              title: 'Morning medication completed',
                              subtitle: 'Metformin 500mg logged successfully',
                              color: S.indigo,
                            ),
                            const _TimelineTile(
                              time: '10:00 AM',
                              title: 'Hydration reminder completed',
                              subtitle: '1 glass added to progress',
                              color: S.cyan,
                            ),
                            const _TimelineTile(
                              time: '03:00 PM',
                              title: 'Blood pressure check pending',
                              subtitle: 'Tap Health to record latest reading',
                              color: S.orange,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void _showSettingsSheet(BuildContext context) {
    final controller = ThemeController.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: S.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: S.divider(context),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 18),
              Text('Appearance', style: S.h3(context)),
              const SizedBox(height: 18),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  S.isDark(context)
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  color: S.indigo,
                ),
                title: Text(
                  S.isDark(context) ? 'Dark mode enabled' : 'Light mode enabled',
                  style: TextStyle(color: S.textPrimary(context)),
                ),
                subtitle: Text(
                  'Switch app appearance',
                  style: S.body2(context),
                ),
                trailing: Switch(
                  value: controller.themeMode == ThemeMode.dark,
                  onChanged: (_) => controller.toggleTheme(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _HeroIconButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.14)),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final String emoji;
  final String title;
  final String value;
  final double progress;
  final Color color;

  const _ProgressRow({
    required this.emoji,
    required this.title,
    required this.value,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: S.textPrimary(context),
                      ),
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: const Duration(milliseconds: 1200),
                curve: Curves.easeOutCubic,
                builder: (_, value, __) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      height: 8,
                      color: S.divider(context),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: value,
                        child: Container(color: color),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeeklyActivityChart extends StatelessWidget {
  const _WeeklyActivityChart();

  @override
  Widget build(BuildContext context) {
    const values = [0.35, 0.52, 0.70, 0.48, 0.82, 0.58, 0.44];
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Weekly activity', style: S.h3(context)),
        const SizedBox(height: 20),
        SizedBox(
          height: 108,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(values.length, (i) {
              final v = values[i];
              return Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: v),
                  duration: Duration(milliseconds: 800 + (i * 120)),
                  curve: Curves.easeOutCubic,
                  builder: (_, value, __) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 22,
                          height: 80 * value,
                          decoration: BoxDecoration(
                            gradient: i == 4
                                ? S.primaryGrad
                                : LinearGradient(
                                    colors: [
                                      S.indigo.withOpacity(0.18),
                                      S.indigo.withOpacity(0.32),
                                    ],
                                  ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(
            days.length,
            (i) => Expanded(
              child: Text(
                days[i],
                textAlign: TextAlign.center,
                style: S.caption(context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RingMetric extends StatelessWidget {
  final String title;
  final String value;
  final String suffix;
  final double progress;
  final Color color;

  const _RingMetric({
    required this.title,
    required this.value,
    required this.suffix,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 88,
          height: 88,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 1300),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) {
              return CustomPaint(
                painter: RingPainter(
                  progress: v,
                  color: color,
                  trackColor: S.divider(context),
                ),
                child: Center(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: S.textPrimary(context),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Text(title, style: S.h3(context).copyWith(fontSize: 16)),
        const SizedBox(height: 2),
        Text(suffix, style: S.caption(context)),
      ],
    );
  }
}

class RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;

  RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: size.width / 2 - 6);

    final basePaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, basePaint);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor;
  }
}

class _TimelineTile extends StatelessWidget {
  final String time;
  final String title;
  final String subtitle;
  final Color color;

  const _TimelineTile({
    required this.time,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 2,
              height: 54,
              color: S.divider(context),
            ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(time, style: S.caption(context)),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: S.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: S.body2(context)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<_ChatItem> _messages = [
    _ChatItem(
      text: 'Hello Margaret. How are you feeling today?',
      isUser: false,
    ),
    _ChatItem(
      text: 'I feel okay, just a little tired this morning.',
      isUser: true,
    ),
    _ChatItem(
      text:
          'That makes sense. Try some water first, and we can review your reminders together.',
      isUser: false,
    ),
  ];

  final List<String> _prompts = [
    'Show my reminders',
    'How is my health today?',
    'What should I do next?',
  ];

  void _send([String? forcedText]) {
    final text = forcedText ?? _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(_ChatItem(text: text, isUser: true));
      _messages.add(
        _ChatItem(
          text:
              'Thanks — I logged that. Would you like help with hydration, medication, or a quick health summary?',
          isUser: false,
        ),
      );
    });

    _controller.clear();

    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 140,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(gradient: S.heroGrad),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ElCare AI',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Companion mode active',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.65),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: S.surface(context),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _prompts
                    .map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => _send(e),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: S.surfaceSoft(context),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: S.border(context)),
                            ),
                            child: Text(
                              e,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: S.textPrimary(context),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (_, i) => _Bubble(item: _messages[i]),
            ),
          ),
          Container(
            color: S.surface(context),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: S.surfaceSoft(context),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: S.border(context)),
                      ),
                      child: TextField(
                        controller: _controller,
                        style: TextStyle(
                          fontSize: 15,
                          color: S.textPrimary(context),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Say something...',
                          hintStyle: TextStyle(color: S.textTertiary(context)),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: S.primaryGrad,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: S.glowPrimary(),
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatItem {
  final String text;
  final bool isUser;

  _ChatItem({required this.text, required this.isUser});
}

class _Bubble extends StatelessWidget {
  final _ChatItem item;

  const _Bubble({required this.item});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: item.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          gradient: item.isUser ? S.primaryGrad : null,
          color: item.isUser ? null : S.surface(context),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(item.isUser ? 18 : 6),
            bottomRight: Radius.circular(item.isUser ? 6 : 18),
          ),
          border: item.isUser ? null : Border.all(color: S.border(context)),
          boxShadow: S.shadowSm(context),
        ),
        child: Text(
          item.text,
          style: TextStyle(
            fontSize: 15,
            height: 1.55,
            color: item.isUser ? Colors.white : S.textPrimary(context),
          ),
        ),
      ),
    );
  }
}

class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const vitals = [
      _VitalData(
        icon: Icons.favorite_rounded,
        title: 'Heart Rate',
        value: '72',
        unit: 'bpm',
        status: 'Normal',
        gradient: S.primaryGrad,
        statusColor: S.green,
      ),
      _VitalData(
        icon: Icons.speed_rounded,
        title: 'Blood Pressure',
        value: '128/84',
        unit: 'mmHg',
        status: 'Elevated',
        gradient: S.dangerGrad,
        statusColor: S.amber,
      ),
      _VitalData(
        icon: Icons.water_drop_rounded,
        title: 'Glucose',
        value: '98',
        unit: 'mg/dL',
        status: 'Normal',
        gradient: S.accentGrad,
        statusColor: S.green,
      ),
      _VitalData(
        icon: Icons.air_rounded,
        title: 'Oxygen',
        value: '97',
        unit: '%',
        status: 'Good',
        gradient: S.successGrad,
        statusColor: S.green,
      ),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(gradient: S.heroGrad),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  child: Row(
                    children: [
                      const Text(
                        'Health Dashboard',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.15),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            _LiveDot(),
                            SizedBox(width: 6),
                            Text(
                              'Live',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -14),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _VitalCard(data: vitals[0])),
                        const SizedBox(width: 12),
                        Expanded(child: _VitalCard(data: vitals[1])),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _VitalCard(data: vitals[2])),
                        const SizedBox(width: 12),
                        Expanded(child: _VitalCard(data: vitals[3])),
                      ],
                    ),
                    const SizedBox(height: 12),
                    PremiumCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Recovery score', style: S.h3(context)),
                          const SizedBox(height: 18),
                          const _RecoveryMeter(score: 84),
                          const SizedBox(height: 16),
                          Text(
                            'Your recovery trend looks good today. Hydration and sleep have the strongest positive effect.',
                            style: S.body2(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    PremiumCard(
                      elevated: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Vital trends', style: S.h3(context)),
                          const SizedBox(height: 18),
                          const _MiniLineChart(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniLineChart extends StatelessWidget {
  const _MiniLineChart();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: CustomPaint(
        painter: LineChartPainter(
          lineColor: S.indigo,
          gridColor: S.divider(context),
        ),
        child: Container(),
      ),
    );
  }
}

class LineChartPainter extends CustomPainter {
  final Color lineColor;
  final Color gridColor;

  LineChartPainter({
    required this.lineColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (int i = 1; i <= 3; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = [
      Offset(0, size.height * 0.70),
      Offset(size.width * 0.15, size.height * 0.55),
      Offset(size.width * 0.30, size.height * 0.62),
      Offset(size.width * 0.45, size.height * 0.34),
      Offset(size.width * 0.60, size.height * 0.40),
      Offset(size.width * 0.75, size.height * 0.28),
      Offset(size.width, size.height * 0.18),
    ];

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final cur = points[i];
      final cx = (prev.dx + cur.dx) / 2;
      path.quadraticBezierTo(cx, prev.dy, cur.dx, cur.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          lineColor.withOpacity(0.25),
          lineColor.withOpacity(0.02),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, strokePaint);

    final dotPaint = Paint()..color = lineColor;
    for (final p in points) {
      canvas.drawCircle(p, 3.8, dotPaint);
      canvas.drawCircle(
        p,
        7,
        Paint()..color = lineColor.withOpacity(0.14),
      );
    }
  }

  @override
  bool shouldRepaint(covariant LineChartPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor;
  }
}

class _LiveDot extends StatefulWidget {
  const _LiveDot();

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.4, end: 1.0).animate(_ctrl),
      child: Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: S.green,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _VitalData {
  final IconData icon;
  final String title;
  final String value;
  final String unit;
  final String status;
  final LinearGradient gradient;
  final Color statusColor;

  const _VitalData({
    required this.icon,
    required this.title,
    required this.value,
    required this.unit,
    required this.status,
    required this.gradient,
    required this.statusColor,
  });
}

class _VitalCard extends StatefulWidget {
  final _VitalData data;

  const _VitalCard({required this.data});

  @override
  State<_VitalCard> createState() => _VitalCardState();
}

class _VitalCardState extends State<_VitalCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.data;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1,
        duration: const Duration(milliseconds: 140),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: S.surface(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: S.border(context)),
            boxShadow: _pressed ? S.shadowMd(context) : S.shadowSm(context),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: d.gradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(d.icon, color: Colors.white, size: 22),
              ),
              const SizedBox(height: 12),
              Text(
                d.value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: S.textPrimary(context),
                ),
              ),
              Text(d.unit, style: S.caption(context)),
              Text(d.title, style: S.caption(context)),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: d.statusColor.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  d.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: d.statusColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecoveryMeter extends StatelessWidget {
  final int score;

  const _RecoveryMeter({required this.score});

  @override
  Widget build(BuildContext context) {
    final progress = score / 100;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Overall recovery',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: S.textPrimary(context),
                ),
              ),
            ),
            Text(
              '$score%',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: S.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: progress),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutCubic,
          builder: (_, value, __) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 10,
                color: S.divider(context),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: value,
                  child: Container(
                    decoration: const BoxDecoration(gradient: S.successGrad),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  int _filterIndex = 0;

  final List<_ReminderItem> reminders = [
    _ReminderItem(
      icon: Icons.medication_rounded,
      title: 'Metformin 500mg',
      subtitle: '8:00 AM · Breakfast',
      done: true,
      gradient: S.primaryGrad,
    ),
    _ReminderItem(
      icon: Icons.restaurant_rounded,
      title: 'Breakfast',
      subtitle: '8:30 AM · Low sugar',
      done: true,
      gradient: S.successGrad,
    ),
    _ReminderItem(
      icon: Icons.water_drop_rounded,
      title: 'Hydration',
      subtitle: '10:00 AM · 1 glass',
      done: true,
      gradient: S.accentGrad,
    ),
    _ReminderItem(
      icon: Icons.medication_rounded,
      title: 'Lisinopril 10mg',
      subtitle: '12:30 PM · BP',
      done: false,
      gradient: S.dangerGrad,
    ),
    _ReminderItem(
      icon: Icons.monitor_heart_rounded,
      title: 'BP check',
      subtitle: '3:00 PM · Log it',
      done: false,
      gradient: S.primaryGrad,
    ),
    _ReminderItem(
      icon: Icons.medication_rounded,
      title: 'Aspirin 81mg',
      subtitle: '8:00 PM · Evening',
      done: false,
      gradient: S.dangerGrad,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final doneCount = reminders.where((e) => e.done).length;

    final filtered = _filterIndex == 0
        ? reminders
        : _filterIndex == 1
            ? reminders.where((e) => !e.done).toList()
            : reminders.where((e) => e.done).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(gradient: S.heroGrad),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                child: Row(
                  children: [
                    const Text(
                      'Reminders',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$doneCount/${reminders.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            color: S.surface(context),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  active: _filterIndex == 0,
                  onTap: () => setState(() => _filterIndex = 0),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Pending',
                  active: _filterIndex == 1,
                  onTap: () => setState(() => _filterIndex = 1),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Done',
                  active: _filterIndex == 2,
                  onTap: () => setState(() => _filterIndex = 2),
                ),
              ],
            ),
          ),
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -6),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final item = filtered[i];
                    return FadeSlideIn(
                      delay: i * 70,
                      child: GestureDetector(
                        onTap: () => setState(() => item.done = !item.done),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: S.surface(context),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: S.border(context)),
                            boxShadow: S.shadowSm(context),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  gradient: item.done ? null : item.gradient,
                                  color: item.done
                                      ? S.divider(context)
                                      : null,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: item.done
                                      ? S.textTertiary(context)
                                      : Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                        decoration: item.done
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: item.done
                                            ? S.textTertiary(context)
                                            : S.textPrimary(context),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.subtitle,
                                      style: S.caption(context),
                                    ),
                                  ],
                                ),
                              ),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  gradient: item.done ? S.successGrad : null,
                                  border: item.done
                                      ? null
                                      : Border.all(
                                          color: S.border(context),
                                          width: 2,
                                        ),
                                  shape: BoxShape.circle,
                                ),
                                child: item.done
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 14,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: active
              ? (S.isDark(context)
                  ? S.indigo.withOpacity(0.18)
                  : const Color(0xFFF1F3FF))
              : S.surfaceSoft(context),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? S.indigo.withOpacity(0.25) : S.border(context),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: active ? S.indigo : S.textSecondary(context),
          ),
        ),
      ),
    );
  }
}

class _ReminderItem {
  final IconData icon;
  final String title;
  final String subtitle;
  bool done;
  final LinearGradient gradient;

  _ReminderItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.gradient,
  });
}

class SOSScreen extends StatefulWidget {
  const SOSScreen({super.key});

  @override
  State<SOSScreen> createState() => _SOSScreenState();
}

class _SOSScreenState extends State<SOSScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  bool activated = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgGrad = activated
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFF4C4C), Color(0xFFCC0000)],
          )
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A2540), Color(0xFF1B3A5C)],
          );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: bgGrad),
        child: SafeArea(
          child: activated ? _activatedView(context) : _idleView(context),
        ),
      ),
    );
  }

  Widget _idleView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 8),
          const Text(
            'Emergency',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the button below if you need help quickly.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.62),
              fontSize: 15,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: 260,
            height: 260,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, __) {
                    final v = _pulse.value;
                    return Container(
                      width: 220 + (18 * v),
                      height: 220 + (18 * v),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: S.red.withOpacity(0.18 * (1 - v)),
                          width: 1.5,
                        ),
                      ),
                    );
                  },
                ),
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, __) {
                    final v = _pulse.value;
                    return Container(
                      width: 190 + (14 * v),
                      height: 190 + (14 * v),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: S.red.withOpacity(0.28 * (1 - v)),
                          width: 1.5,
                        ),
                      ),
                    );
                  },
                ),
                GestureDetector(
                  onTap: () => setState(() => activated = true),
                  child: Container(
                    width: 176,
                    height: 176,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: S.dangerGrad,
                      boxShadow: [
                        BoxShadow(
                          color: S.red.withOpacity(0.42),
                          blurRadius: 36,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.sos_rounded,
                            color: Colors.white, size: 52),
                        SizedBox(height: 6),
                        Text(
                          'SOS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Tap to activate',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Row(
            children: const [
              Expanded(child: _SosContact(name: 'James', role: 'Son', emoji: '👨')),
              SizedBox(width: 10),
              Expanded(child: _SosContact(name: 'Sarah', role: 'Daughter', emoji: '👩')),
              SizedBox(width: 10),
              Expanded(child: _SosContact(name: 'Dr. Chen', role: 'Doctor', emoji: '🩺')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _activatedView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_rounded, color: Colors.white, size: 72),
            const SizedBox(height: 24),
            const Text(
              'Alert Sent!',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Contacts have been notified and location sharing is ready.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.72),
              ),
            ),
            const SizedBox(height: 32),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.14)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '✓ Notified: James, Sarah, Dr. Chen',
                    style: TextStyle(color: Colors.white, height: 1.7),
                  ),
                  Text(
                    '✓ Location ready to share',
                    style: TextStyle(color: Colors.white, height: 1.7),
                  ),
                  Text(
                    '✓ Emergency response option available',
                    style: TextStyle(color: Colors.white, height: 1.7),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            GradientButton(
              label: 'Reset alert',
              icon: Icons.refresh_rounded,
              onTap: () => setState(() => activated = false),
            ),
          ],
        ),
      ),
    );
  }
}

class _SosContact extends StatelessWidget {
  final String name;
  final String role;
  final String emoji;

  const _SosContact({
    required this.name,
    required this.role,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            role,
            style: TextStyle(
              color: Colors.white.withOpacity(0.62),
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}