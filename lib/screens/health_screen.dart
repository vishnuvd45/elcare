import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/responsive.dart';
import '../widgets/premium_card.dart';
import '../services/services.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  final _healthService = HealthDataService();
  final _wearableService = WearableService();

  int _heartRate = 0;
  int _systolic = 0;
  int _diastolic = 0;
  int _glucose = 0;
  int _oxygenSat = 0;
  bool _bleConnected = false;
  bool _wearableConnected = false;
  StreamSubscription? _hrSub;
  StreamSubscription? _bpSub;
  StreamSubscription? _glucoseSub;

  @override
  void initState() {
    super.initState();
    _listenToStreams();
    _loadWearableData();
  }

  void _listenToStreams() {
    _hrSub = _healthService.heartRateStream.listen((val) {
      if (mounted) setState(() { _heartRate = val; _bleConnected = true; });
    });
    _bpSub = _healthService.bloodPressureStream.listen((val) {
      if (mounted) setState(() { _systolic = val ~/ 1000; _diastolic = val % 1000; });
    });
    _glucoseSub = _healthService.glucoseStream.listen((val) {
      if (mounted) setState(() => _glucose = val);
    });
  }

  Future<void> _loadWearableData() async {
    try {
      final snapshot = await _wearableService.fetchAppleHealthOrGoogleFit();
      if (snapshot != null && mounted) {
        setState(() {
          _wearableConnected = true;
          if (snapshot.heartRate > 0) _heartRate = snapshot.heartRate.round();
          if (snapshot.oxygenSaturation > 0) _oxygenSat = snapshot.oxygenSaturation.round();
        });
      }
    } catch (_) {
      // Wearable not available — use BLE or defaults
    }
  }

  @override
  void dispose() {
    _hrSub?.cancel();
    _bpSub?.cancel();
    _glucoseSub?.cancel();
    super.dispose();
  }

  String _statusFor(String type, num value) {
    if (type == 'heartRate') {
      if (value < 50 || value > 120) return 'Critical';
      if (value < 60 || value > 100) return 'Warning';
      return 'Normal';
    }
    if (type == 'glucose') {
      if (value < 54 || value > 250) return 'Critical';
      if (value < 70 || value > 180) return 'Warning';
      return 'Normal';
    }
    if (type == 'oxygenSat') {
      if (value < 90) return 'Critical';
      if (value < 95) return 'Warning';
      return 'Good';
    }
    return 'Normal';
  }

  Color _colorFor(String status) {
    if (status == 'Critical') return S.red;
    if (status == 'Warning' || status == 'Elevated') return S.amber;
    return S.green;
  }

  @override
  Widget build(BuildContext context) {
    final hrStatus = _statusFor('heartRate', _heartRate);
    final bpStatus = _systolic > 130 || _diastolic > 85 ? 'Elevated' : 'Normal';
    final glStatus = _statusFor('glucose', _glucose);
    final o2Status = _statusFor('oxygenSat', _oxygenSat);

    final vitals = [
      _VitalData(
        icon: Icons.favorite_rounded,
        title: 'Heart Rate',
        value: _heartRate > 0 ? '$_heartRate' : '--',
        unit: 'bpm',
        status: _heartRate > 0 ? hrStatus : 'Waiting',
        gradient: S.primaryGrad,
        statusColor: _heartRate > 0 ? _colorFor(hrStatus) : S.amber,
      ),
      _VitalData(
        icon: Icons.speed_rounded,
        title: 'Blood Pressure',
        value: _systolic > 0 ? '$_systolic/$_diastolic' : '--/--',
        unit: 'mmHg',
        status: _systolic > 0 ? bpStatus : 'Waiting',
        gradient: S.dangerGrad,
        statusColor: _systolic > 0 ? _colorFor(bpStatus) : S.amber,
      ),
      _VitalData(
        icon: Icons.water_drop_rounded,
        title: 'Glucose',
        value: _glucose > 0 ? '$_glucose' : '--',
        unit: 'mg/dL',
        status: _glucose > 0 ? glStatus : 'Waiting',
        gradient: S.accentGrad,
        statusColor: _glucose > 0 ? _colorFor(glStatus) : S.amber,
      ),
      _VitalData(
        icon: Icons.air_rounded,
        title: 'Oxygen',
        value: _oxygenSat > 0 ? '$_oxygenSat' : '--',
        unit: '%',
        status: _oxygenSat > 0 ? o2Status : 'Waiting',
        gradient: S.successGrad,
        statusColor: _oxygenSat > 0 ? _colorFor(o2Status) : S.amber,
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
                padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
                child: ResponsiveContent(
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
                    // Connection status row
                    Row(
                      children: [
                        _ConnectionChip(
                          label: _bleConnected ? 'BLE Connected' : 'Scan BLE',
                          icon: Icons.bluetooth_rounded,
                          connected: _bleConnected,
                          onTap: () => _healthService.scanAndConnect(),
                        ),
                        const SizedBox(width: 8),
                        _ConnectionChip(
                          label: _wearableConnected ? 'Wearable Synced' : 'Sync Wearable',
                          icon: Icons.watch_rounded,
                          connected: _wearableConnected,
                          onTap: () => _loadWearableData(),
                        ),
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
          ),
        ],
      ),
    );
  }
}

// ─── Helper widgets ──────────────────────────────────────────────

class _MiniLineChart extends StatelessWidget {
  const _MiniLineChart();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: CustomPaint(
        painter: _LineChartPainter(
          lineColor: S.indigo,
          gridColor: S.divider(context),
        ),
        child: Container(),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final Color lineColor;
  final Color gridColor;

  _LineChartPainter({required this.lineColor, required this.gridColor});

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
      canvas.drawCircle(p, 7, Paint()..color = lineColor.withOpacity(0.14));
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor || oldDelegate.gridColor != gridColor;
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

class _ConnectionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool connected;
  final VoidCallback onTap;

  const _ConnectionChip({
    required this.label,
    required this.icon,
    required this.connected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: connected ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: connected ? S.green.withOpacity(0.08) : S.surface(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: connected ? S.green.withOpacity(0.3) : S.border(context),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: connected ? S.green : S.textSecondary(context)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: connected ? S.green : S.textSecondary(context),
                  ),
                  overflow: TextOverflow.ellipsis,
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
