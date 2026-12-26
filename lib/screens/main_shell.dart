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

  static const _navItems = [
    _NavItem(Icons.home_rounded, 'Home'),
    _NavItem(Icons.chat_rounded, 'Chat'),
    _NavItem(Icons.monitor_heart_rounded, 'Health'),
    _NavItem(Icons.notifications_rounded, 'Alerts'),
    _NavItem(Icons.sos_rounded, 'SOS'),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 768; // Tablet / web breakpoint

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            // Side navigation rail for tablet/web
            Container(
              width: 80,
              decoration: BoxDecoration(
                color: S.surface(context),
                border: Border(right: BorderSide(color: S.border(context))),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    // App logo
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: S.primaryGrad,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(height: 28),
                    ...List.generate(_navItems.length, (i) {
                      final item = _navItems[i];
                      final isSos = i == 4;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: _RailTab(
                          icon: item.icon,
                          label: item.label,
                          active: _idx == i,
                          isSos: isSos,
                          onTap: () => setState(() => _idx = i),
                        ),
                      );
                    }),
                    const Spacer(),
                  ],
                ),
              ),
            ),
            // Main content
            Expanded(
              child: IndexedStack(index: _idx, children: _screens),
            ),
          ],
        ),
      );
    }

    // Mobile layout with bottom nav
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
              children: List.generate(_navItems.length, (i) {
                final item = _navItems[i];
                if (i == 4) {
                  return _SosNavTab(
                    active: _idx == i,
                    onTap: () => setState(() => _idx = i),
                  );
                }
                return _NavTab(
                  icon: item.icon,
                  label: item.label,
                  active: _idx == i,
                  onTap: () => setState(() => _idx = i),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem(this.icon, this.label);
}

class _RailTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final bool isSos;
  final VoidCallback onTap;

  const _RailTab({
    required this.icon,
    required this.label,
    required this.active,
    this.isSos = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 64,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active
              ? (isSos ? S.red.withOpacity(0.1) : S.indigo.withOpacity(0.08))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: active
                  ? (isSos ? S.red : S.indigo)
                  : S.textTertiary(context),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active
                    ? (isSos ? S.red : S.indigo)
                    : S.textTertiary(context),
              ),
            ),
          ],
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
