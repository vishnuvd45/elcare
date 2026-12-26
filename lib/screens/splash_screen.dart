import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/theme.dart';
import 'login_screen.dart';
import 'main_shell.dart';

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with TickerProviderStateMixin {
  late final AnimationController _logoCtrl;
  late final AnimationController _bgCtrl;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) {
      // Check if user is already signed in
      final user = FirebaseAuth.instance.currentUser;
      return user != null ? const MainShell() : const LoginScreen();
    }
    return Scaffold(
      body: Stack(
        children: [
          Container(decoration: const BoxDecoration(gradient: S.heroGrad)),
          Positioned(
            top: -80,
            right: -80,
            child: _GlowCircle(ctrl: _bgCtrl, color: S.indigo, size: 260),
          ),
          Positioned(
            bottom: -60,
            left: -40,
            child: _GlowCircle(ctrl: _bgCtrl, color: S.cyan, size: 200),
          ),
          Center(
            child: FadeTransition(
              opacity: CurvedAnimation(
                parent: _logoCtrl,
                curve: Curves.easeOut,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      gradient: S.primaryGrad,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: S.glowPrimary(),
                    ),
                    child: const Icon(
                      Icons.health_and_safety_rounded,
                      color: Colors.white,
                      size: 44,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'ElCare',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Premium elder care',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontSize: 15,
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

class _GlowCircle extends StatelessWidget {
  final AnimationController ctrl;
  final Color color;
  final double size;

  const _GlowCircle({
    required this.ctrl,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        final v = (sin(ctrl.value * 2 * pi) + 1) / 2;
        return Container(
          width: size + (20 * v),
          height: size + (20 * v),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withOpacity(0.18 * v),
                color.withOpacity(0),
              ],
            ),
          ),
        );
      },
    );
  }
}
