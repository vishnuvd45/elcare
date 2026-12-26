import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/responsive.dart';
import '../widgets/fade_slide_in.dart';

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
                child: ResponsiveContent(
                child: ListView.builder(
                  padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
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
                                  color:
                                      item.done ? S.divider(context) : null,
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                  gradient:
                                      item.done ? S.successGrad : null,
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
