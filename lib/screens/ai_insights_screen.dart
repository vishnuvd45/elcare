import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/premium_card.dart';
import '../models/models.dart';
import '../services/ai_insights_service.dart';

class AiInsightsScreen extends StatefulWidget {
  const AiInsightsScreen({super.key});

  @override
  State<AiInsightsScreen> createState() => _AiInsightsScreenState();
}

class _AiInsightsScreenState extends State<AiInsightsScreen> {
  final _aiService = AiInsightsService();
  List<HealthPrediction> _predictions = [];
  String _dailySummary = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadInsights();
  }

  Future<void> _loadInsights() async {
    setState(() => _loading = true);

    // Generate daily summary with sample data for now
    _dailySummary = await _aiService.generateDailySummary(
      readings: [],
      userName: 'there',
    );

    // Generate sample predictions
    _predictions = [
      HealthPrediction(
        metric: 'Heart Rate',
        severity: AlertSeverity.info,
        trend: AlertTrend.stable,
        message: 'Your heart rate has been consistent over the past week.',
        recommendation: 'Continue your current activity level. Great job!',
        confidence: 0.85,
        forecast: [72, 73, 71, 72, 74],
      ),
      HealthPrediction(
        metric: 'Blood Pressure',
        severity: AlertSeverity.warning,
        trend: AlertTrend.declining,
        message: 'Blood pressure shows a slight upward trend.',
        recommendation: 'Consider reducing sodium intake and increasing water consumption.',
        confidence: 0.72,
        forecast: [128, 130, 131, 132, 133],
      ),
      HealthPrediction(
        metric: 'Activity',
        severity: AlertSeverity.info,
        trend: AlertTrend.improving,
        message: 'Your daily step count has been improving this week.',
        recommendation: 'Aim for 6,000 steps daily for optimal health.',
        confidence: 0.90,
        forecast: [3200, 3500, 3800, 4100, 4400],
      ),
    ];

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const Text(
                            'AI Health Insights',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Powered by predictive analytics',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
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
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.all(20),
                child: _loading
                    ? const Center(child: Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator(),
                      ))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Daily Summary Card
                          PremiumCard(
                            elevated: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        gradient: S.primaryGrad,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.summarize_rounded, color: Colors.white, size: 18),
                                    ),
                                    const SizedBox(width: 12),
                                    Text('Daily Summary', style: S.h3(context)),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(_dailySummary, style: S.body2(context)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text('Predictive Insights', style: S.h3(context)),
                          const SizedBox(height: 12),
                          ..._predictions.map((p) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _PredictionCard(prediction: p),
                          )),
                          const SizedBox(height: 20),
                          // AI Wellness Tips
                          PremiumCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.lightbulb_rounded, color: S.amber, size: 22),
                                    const SizedBox(width: 10),
                                    Text('AI Wellness Tips', style: S.h3(context)),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                _WellnessTip(
                                  icon: Icons.water_drop_rounded,
                                  tip: 'Stay hydrated — aim for 8 glasses of water today.',
                                ),
                                const SizedBox(height: 10),
                                _WellnessTip(
                                  icon: Icons.self_improvement_rounded,
                                  tip: 'Try 5 minutes of deep breathing before bed for better sleep.',
                                ),
                                const SizedBox(height: 10),
                                _WellnessTip(
                                  icon: Icons.directions_walk_rounded,
                                  tip: 'A short 10-minute walk after meals can help digestion.',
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
        ],
      ),
    );
  }
}

class _PredictionCard extends StatelessWidget {
  final HealthPrediction prediction;
  const _PredictionCard({required this.prediction});

  @override
  Widget build(BuildContext context) {
    final severityColor = prediction.severity == AlertSeverity.critical
        ? S.red
        : prediction.severity == AlertSeverity.warning
            ? S.amber
            : S.green;

    final trendIcon = prediction.trend == AlertTrend.improving
        ? Icons.trending_up_rounded
        : prediction.trend == AlertTrend.declining
            ? Icons.trending_down_rounded
            : Icons.trending_flat_rounded;

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: severityColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(trendIcon, color: severityColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  prediction.metric,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: S.textPrimary(context),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: severityColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${(prediction.confidence * 100).round()}% conf.',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: severityColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(prediction.message, style: S.body2(context)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: S.indigo.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.tips_and_updates_rounded, color: S.indigo, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    prediction.recommendation,
                    style: TextStyle(
                      fontSize: 13,
                      color: S.textSecondary(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WellnessTip extends StatelessWidget {
  final IconData icon;
  final String tip;
  const _WellnessTip({required this.icon, required this.tip});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: S.indigo),
        const SizedBox(width: 10),
        Expanded(child: Text(tip, style: S.body2(context))),
      ],
    );
  }
}
