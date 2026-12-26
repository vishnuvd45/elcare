import 'package:flutter/material.dart';
import '../core/theme.dart';

class StatsCard extends StatefulWidget {
  final String label;
  final int value;
  final String suffix;
  final LinearGradient gradient;

  const StatsCard({
    super.key,
    required this.label,
    required this.value,
    required this.suffix,
    required this.gradient,
  });

  @override
  State<StatsCard> createState() => _StatsCardState();
}

class _StatsCardState extends State<StatsCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<int> _count;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _count = IntTween(begin: 0, end: widget.value).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: S.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: S.border(context)),
        boxShadow: S.shadowSm(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: widget.gradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.show_chart_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(height: 10),
          AnimatedBuilder(
            animation: _count,
            builder: (_, __) => Text(
              '${_count.value}${widget.suffix}',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: S.textPrimary(context),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(widget.label, style: S.caption(context)),
        ],
      ),
    );
  }
}
