import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/theme.dart';
import '../core/responsive.dart';
import 'login_screen.dart';
import 'ai_insights_screen.dart';
import 'family_screen.dart';
import '../widgets/premium_card.dart';
import '../widgets/section_header.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/feature_card.dart';
import '../widgets/stats_card.dart';
import '../widgets/ring_painter.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  String _userName() {
    final user = FirebaseAuth.instance.currentUser;
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      return user.displayName!.split(' ').first;
    }
    return user?.email?.split('@').first ?? 'Friend';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero header
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(gradient: S.heroGrad),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _greeting(),
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.65),
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _userName(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _HeroIconButton(
                            icon: Icons.notifications_none_rounded,
                            onTap: () {},
                          ),
                          const SizedBox(width: 10),
                          _HeroIconButton(
                            icon: Icons.settings_outlined,
                            onTap: () => _showSettings(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Care summary
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: S.green.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.check_circle_rounded,
                                color: S.green,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Health status: Good',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '3 of 6 tasks done today',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.55),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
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

          // Main content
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
                padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
                child: ResponsiveContent(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Quick actions',
                        eyebrow: 'Your toolkit',
                      ),
                      _buildQuickActions(context),
                      const SizedBox(height: 28),

                      // Progress + chart side by side on wide screens
                      Responsive.isMobile(context)
                          ? _buildProgressAndChart(context)
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _buildProgressSection(context)),
                                const SizedBox(width: 20),
                                Expanded(child: _buildChartAndRings(context)),
                              ],
                            ),
                      const SizedBox(height: 28),

                      // Timeline
                      const SectionHeader(
                        title: 'Today\'s timeline',
                        eyebrow: 'Activity',
                      ),
                      _TimelineTile(
                        time: '8:00 AM',
                        title: 'Metformin taken',
                        subtitle: 'Medication · On time',
                        color: S.green,
                        icon: Icons.check_circle_rounded,
                      ),
                      _TimelineTile(
                        time: '9:15 AM',
                        title: 'Blood pressure',
                        subtitle: '128/84 mmHg · Elevated',
                        color: S.amber,
                        icon: Icons.speed_rounded,
                      ),
                      _TimelineTile(
                        time: '10:30 AM',
                        title: 'Morning walk',
                        subtitle: '2,100 steps · 22 min',
                        color: S.indigo,
                        icon: Icons.directions_walk_rounded,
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

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      _QuickAction(Icons.medication_rounded, 'Medications', S.primaryGrad, null),
      _QuickAction(Icons.monitor_heart_rounded, 'Health', S.successGrad, null),
      _QuickAction(Icons.smart_toy_rounded, 'AI Chat', S.accentGrad, null),
      _QuickAction(Icons.calendar_today_rounded, 'Visits', S.dangerGrad, null),
      _QuickAction(
        Icons.auto_awesome,
        'AI Insights',
        const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)]),
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AiInsightsScreen())),
      ),
      _QuickAction(
        Icons.family_restroom_rounded,
        'Family',
        const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)]),
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FamilyScreen())),
      ),
    ];

    // Use a wrap/grid on wider screens so all actions show in one adaptive grid
    final cols = Responsive.isMobile(context) ? 4 : 6;
    final rows = <Widget>[];
    for (var i = 0; i < actions.length; i += cols) {
      final rowItems = actions.sublist(i, (i + cols).clamp(0, actions.length));
      rows.add(Row(
        children: [
          for (var j = 0; j < cols; j++) ...[
            if (j > 0) const SizedBox(width: 10),
            Expanded(
              child: j < rowItems.length
                  ? FadeSlideIn(
                      delay: (i + j) * 80,
                      child: GestureDetector(
                        onTap: rowItems[j].onTap,
                        child: FeatureCard(
                          icon: rowItems[j].icon,
                          label: rowItems[j].label,
                          gradient: rowItems[j].gradient,
                        ),
                      ),
                    )
                  : const SizedBox(),
            ),
          ],
        ],
      ));
      if (i + cols < actions.length) rows.add(const SizedBox(height: 10));
    }
    return Column(children: rows);
  }

  Widget _buildProgressSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Daily progress', eyebrow: 'Today'),
        _ProgressRow(label: 'Hydration', value: 0.65, color: S.cyan, detail: '5 / 8 glasses'),
        const SizedBox(height: 10),
        _ProgressRow(label: 'Steps', value: 0.42, color: S.green, detail: '4,200 / 10,000'),
        const SizedBox(height: 10),
        _ProgressRow(label: 'Sleep', value: 0.88, color: S.indigo, detail: '7h 02m / 8h'),
      ],
    );
  }

  Widget _buildChartAndRings(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Weekly activity', eyebrow: 'This week'),
        PremiumCard(child: const _WeeklyActivityChart()),
        const SizedBox(height: 20),
        _buildRingMetrics(context),
      ],
    );
  }

  Widget _buildRingMetrics(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: PremiumCard(
            child: Column(
              children: [
                SizedBox(
                  width: 80, height: 80,
                  child: CustomPaint(
                    painter: RingPainter(progress: 0.72, color: S.red, trackColor: S.divider(context)),
                    child: Center(
                      child: Text('72', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: S.textPrimary(context))),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Heart rate', style: S.caption(context)),
                Text('bpm', style: S.caption(context)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PremiumCard(
            child: Column(
              children: [
                SizedBox(
                  width: 80, height: 80,
                  child: CustomPaint(
                    painter: RingPainter(progress: 0.97, color: S.green, trackColor: S.divider(context)),
                    child: Center(
                      child: Text('97', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: S.textPrimary(context))),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Oxygen', style: S.caption(context)),
                Text('%', style: S.caption(context)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile: stacked progress, then chart. Used when !isWide.
  Widget _buildProgressAndChart(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Daily progress', eyebrow: 'Today'),
        _ProgressRow(label: 'Hydration', value: 0.65, color: S.cyan, detail: '5 / 8 glasses'),
        const SizedBox(height: 10),
        _ProgressRow(label: 'Steps', value: 0.42, color: S.green, detail: '4,200 / 10,000'),
        const SizedBox(height: 10),
        _ProgressRow(label: 'Sleep', value: 0.88, color: S.indigo, detail: '7h 02m / 8h'),
        const SizedBox(height: 28),
        const SectionHeader(title: 'Weekly activity', eyebrow: 'This week'),
        PremiumCard(child: const _WeeklyActivityChart()),
        const SizedBox(height: 28),
        _buildRingMetrics(context),
      ],
    );
  }

  void _showSettings(BuildContext context) {
    final tc = ThemeController.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: S.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: S.divider(context),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 20),
            Text('Settings', style: S.h2(context)),
            const SizedBox(height: 20),
            ListTile(
              leading: Icon(
                tc.isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              ),
              title: const Text('Dark mode'),
              trailing: Switch(
                value: tc.isDark,
                onChanged: (_) => tc.toggle(),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.red),
              title: const Text(
                'Sign out',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () async {
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => const LoginScreen(),
                    ),
                    (_) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeroIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Icon(icon, color: Colors.white.withOpacity(0.7), size: 20),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final String detail;

  const _ProgressRow({
    required this.label,
    required this.value,
    required this.color,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Column(
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.5,
                  color: S.textPrimary(context),
                ),
              ),
              const Spacer(),
              Text(detail, style: S.caption(context)),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 8,
                color: S.divider(context),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: v,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, color.withOpacity(0.7)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyActivityChart extends StatelessWidget {
  const _WeeklyActivityChart();

  @override
  Widget build(BuildContext context) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final values = [0.6, 0.8, 0.45, 0.92, 0.7, 0.35, 0.55];

    return SizedBox(
      height: 130,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (i) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: values[i]),
                        duration: Duration(milliseconds: 600 + (i * 80)),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => FractionallySizedBox(
                          heightFactor: v,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: i == 3
                                  ? S.primaryGrad
                                  : LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        S.indigo.withOpacity(0.15),
                                        S.indigo.withOpacity(0.35),
                                      ],
                                    ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    days[i],
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight:
                          i == 3 ? FontWeight.w700 : FontWeight.w500,
                      color: i == 3
                          ? S.indigo
                          : S.textTertiary(context),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback? onTap;
  const _QuickAction(this.icon, this.label, this.gradient, this.onTap);
}

class _TimelineTile extends StatelessWidget {
  final String time;
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _TimelineTile({
    required this.time,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(
              time,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: S.textTertiary(context),
              ),
            ),
          ),
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              Container(
                width: 2,
                height: 28,
                color: S.divider(context),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: S.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: S.caption(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
