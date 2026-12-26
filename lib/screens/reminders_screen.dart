import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/responsive.dart';
import '../services/services.dart';
import '../widgets/fade_slide_in.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final _svc = ReminderService();
  int _filterIndex = 0;
  bool _seeded = false;

  @override
  void initState() {
    super.initState();
    _seedOnce();
  }

  Future<void> _seedOnce() async {
    if (_seeded) return;
    _seeded = true;
    await _svc.seedDefaults();
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'medication':
        return Icons.medication_rounded;
      case 'hydration':
        return Icons.water_drop_rounded;
      case 'checkup':
        return Icons.monitor_heart_rounded;
      case 'meal':
        return Icons.restaurant_rounded;
      case 'activity':
        return Icons.directions_walk_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  LinearGradient _gradientFor(String type) {
    switch (type) {
      case 'medication':
        return S.dangerGrad;
      case 'hydration':
        return S.accentGrad;
      case 'checkup':
        return S.primaryGrad;
      case 'meal':
        return S.successGrad;
      case 'activity':
        return S.primaryGrad;
      default:
        return S.primaryGrad;
    }
  }

  void _showAddDialog() {
    final titleCtrl = TextEditingController();
    final subtitleCtrl = TextEditingController();
    String selectedType = 'medication';
    TimeOfDay selectedTime = TimeOfDay.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            decoration: BoxDecoration(
              color: S.surface(ctx),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: S.divider(ctx),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'New Reminder',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: S.textPrimary(ctx),
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Metformin 500mg',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: subtitleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Note',
                    hintText: 'e.g. Take with breakfast',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Type selector
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in [
                      'medication',
                      'meal',
                      'hydration',
                      'checkup',
                      'activity'
                    ])
                      ChoiceChip(
                        label: Text(
                            t[0].toUpperCase() + t.substring(1)),
                        selected: selectedType == t,
                        onSelected: (_) =>
                            setSheetState(() => selectedType = t),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                // Time picker
                GestureDetector(
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: ctx,
                      initialTime: selectedTime,
                    );
                    if (picked != null) {
                      setSheetState(() => selectedTime = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: S.border(ctx)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.schedule, color: S.textSecondary(ctx)),
                        const SizedBox(width: 12),
                        Text(
                          selectedTime.format(ctx),
                          style: TextStyle(
                            fontSize: 15,
                            color: S.textPrimary(ctx),
                          ),
                        ),
                        const Spacer(),
                        Text('Tap to change',
                            style: S.caption(ctx)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: S.primaryGrad,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        if (titleCtrl.text.trim().isEmpty) return;
                        final now = DateTime.now();
                        final scheduled = DateTime(
                          now.year,
                          now.month,
                          now.day,
                          selectedTime.hour,
                          selectedTime.minute,
                        );
                        _svc.add(ReminderItem(
                          id: '',
                          title: titleCtrl.text.trim(),
                          subtitle: subtitleCtrl.text.trim().isEmpty
                              ? '${selectedTime.format(ctx)} · $selectedType'
                              : subtitleCtrl.text.trim(),
                          type: selectedType,
                          done: false,
                          scheduledAt: scheduled,
                        ));
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Add Reminder',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        backgroundColor: S.indigo,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<List<ReminderItem>>(
        stream: _svc.todayStream(),
        builder: (context, snapshot) {
          final reminders = snapshot.data ?? [];
          final doneCount = reminders.where((e) => e.done).length;

          final filtered = _filterIndex == 0
              ? reminders
              : _filterIndex == 1
                  ? reminders.where((e) => !e.done).toList()
                  : reminders.where((e) => e.done).toList();

          return Column(
            children: [
              // Header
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
                              horizontal: 12, vertical: 6),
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

              // Filter chips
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

              // List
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
                      child: snapshot.connectionState ==
                              ConnectionState.waiting
                          ? const Center(child: CircularProgressIndicator())
                          : filtered.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.check_circle_outline,
                                          size: 56,
                                          color: S.textTertiary(context)),
                                      const SizedBox(height: 12),
                                      Text(
                                        _filterIndex == 1
                                            ? 'All done for today!'
                                            : 'No reminders yet',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: S.textSecondary(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  padding: EdgeInsets.all(
                                      Responsive.horizontalPadding(context)),
                                  itemCount: filtered.length,
                                  itemBuilder: (_, i) {
                                    final item = filtered[i];
                                    final icon = _iconFor(item.type);
                                    final grad = _gradientFor(item.type);
                                    return FadeSlideIn(
                                      delay: i * 70,
                                      child: Dismissible(
                                        key: Key(item.id),
                                        direction:
                                            DismissDirection.endToStart,
                                        background: Container(
                                          alignment: Alignment.centerRight,
                                          padding:
                                              const EdgeInsets.only(right: 24),
                                          margin: const EdgeInsets.only(
                                              bottom: 10),
                                          decoration: BoxDecoration(
                                            color: Colors.red.shade400,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: const Icon(Icons.delete,
                                              color: Colors.white),
                                        ),
                                        onDismissed: (_) =>
                                            _svc.delete(item.id),
                                        child: GestureDetector(
                                          onTap: () => _svc.toggleDone(
                                              item.id, !item.done),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 220),
                                            margin: const EdgeInsets.only(
                                                bottom: 10),
                                            padding:
                                                const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: S.surface(context),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                  color:
                                                      S.border(context)),
                                              boxShadow:
                                                  S.shadowSm(context),
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 42,
                                                  height: 42,
                                                  decoration: BoxDecoration(
                                                    gradient: item.done
                                                        ? null
                                                        : grad,
                                                    color: item.done
                                                        ? S.divider(context)
                                                        : null,
                                                    borderRadius:
                                                        BorderRadius
                                                            .circular(14),
                                                  ),
                                                  child: Icon(
                                                    icon,
                                                    color: item.done
                                                        ? S.textTertiary(
                                                            context)
                                                        : Colors.white,
                                                    size: 20,
                                                  ),
                                                ),
                                                const SizedBox(width: 14),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        item.title,
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight
                                                                  .w600,
                                                          fontSize: 15,
                                                          decoration:
                                                              item.done
                                                                  ? TextDecoration
                                                                      .lineThrough
                                                                  : null,
                                                          color: item.done
                                                              ? S.textTertiary(
                                                                  context)
                                                              : S.textPrimary(
                                                                  context),
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                          height: 3),
                                                      Text(
                                                        item.subtitle,
                                                        style: S.caption(
                                                            context),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                AnimatedContainer(
                                                  duration: const Duration(
                                                      milliseconds: 220),
                                                  width: 24,
                                                  height: 24,
                                                  decoration: BoxDecoration(
                                                    gradient: item.done
                                                        ? S.successGrad
                                                        : null,
                                                    border: item.done
                                                        ? null
                                                        : Border.all(
                                                            color: S.border(
                                                                context),
                                                            width: 2,
                                                          ),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: item.done
                                                      ? const Icon(
                                                          Icons.check,
                                                          color:
                                                              Colors.white,
                                                          size: 14,
                                                        )
                                                      : null,
                                                ),
                                              ],
                                            ),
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
          );
        },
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
