import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'home_screen.dart';
import 'chat_screen.dart';
import 'health_screen.dart';
import 'reminders_screen.dart';
import 'sos_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0;

  final _screens = const [
    HomeScreen(),
    ChatScreen(),
    HealthScreen(),
    RemindersScreen(),
    SOSScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _idx, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: S.surface(context),
          border: Border(top: BorderSide(color: S.border(context))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                _NavTab(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  active: _idx == 0,
                  onTap: () => setState(() => _idx = 0),
                ),
                _NavTab(
                  icon: Icons.chat_rounded,
                  label: 'Chat',
                  active: _idx == 1,
                  onTap: () => setState(() => _idx = 1),
                ),
                _NavTab(
                  icon: Icons.monitor_heart_rounded,
                  label: 'Health',
                  active: _idx == 2,
                  onTap: () => setState(() => _idx = 2),
                ),
                _NavTab(
                  icon: Icons.notifications_rounded,
                  label: 'Alerts',
                  active: _idx == 3,
                  onTap: () => setState(() => _idx = 3),
                ),
                _SosNavTab(
                  active: _idx == 4,
                  onTap: () => setState(() => _idx = 4),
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
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 24,
                color: active ? S.indigo : S.textTertiary(context),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? S.indigo : S.textTertiary(context),
                ),
              ),
            ],
          ),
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
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: active ? S.dangerGrad : null,
                color: active ? null : S.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.sos_rounded,
                size: 18,
                color: active ? Colors.white : S.red,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'SOS',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? S.red : S.textTertiary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
