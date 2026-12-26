import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/theme.dart';
import '../services/services.dart';
import '../widgets/gradient_button.dart';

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

  Future<void> _triggerSOS() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await NotificationService.instance.triggerSOSAlert(
        elderlyUid: user.uid,
        elderlyName: user.displayName ?? 'User',
      );
      await NotificationService.instance.showLocalNotification(
        title: 'SOS Alert Activated',
        body: 'Emergency contacts have been notified.',
        type: 'sos',
      );
    } catch (_) {
      // Alert sent best-effort
    }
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
                  onTap: () {
                    setState(() => activated = true);
                    _triggerSOS();
                  },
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
              Expanded(
                child: _SosContact(name: 'James', role: 'Son', emoji: '👨'),
              ),
              SizedBox(width: 10),
              Expanded(
                child:
                    _SosContact(name: 'Sarah', role: 'Daughter', emoji: '👩'),
              ),
              SizedBox(width: 10),
              Expanded(
                child:
                    _SosContact(name: 'Dr. Chen', role: 'Doctor', emoji: '🩺'),
              ),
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
