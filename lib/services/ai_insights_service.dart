import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

/// AI-powered health insights service that generates personalized
/// health recommendations based on user data
class AiInsightsService {
  static const _baseUrl = 'https://elcare-api.railway.app';

  /// Generate a daily health summary based on readings
  Future<String> generateDailySummary({
    required List<HealthReading> readings,
    required String userName,
  }) async {
    if (readings.isEmpty) {
      return 'No health data recorded yet today. Connect a device or add readings manually to get personalized insights.';
    }

    final hrReadings = readings.where((r) => r.type == ReadingType.heartRate);
    final bpReadings = readings.where((r) => r.type == ReadingType.bloodPressure);
    final glucoseReadings = readings.where((r) => r.type == ReadingType.glucose);

    final parts = <String>[];
    parts.add('Good day, $userName! Here\'s your health summary:\n');

    if (hrReadings.isNotEmpty) {
      final avg = hrReadings.map((r) => r.value).reduce((a, b) => a + b) / hrReadings.length;
      final status = avg < 60 ? 'below average' : avg > 100 ? 'elevated' : 'healthy';
      parts.add('Heart Rate: Average ${avg.round()} bpm ($status). '
          '${avg > 100 ? "Consider relaxation exercises." : "Keep it up!"}');
    }

    if (bpReadings.isNotEmpty) {
      final latest = bpReadings.first;
      final systolic = latest.value;
      final concern = systolic > 130 ? ' Consider reducing salt intake and staying hydrated.' : '';
      parts.add('Blood Pressure: ${systolic.round()}/${latest.secondaryValue?.round() ?? "--"} mmHg.$concern');
    }

    if (glucoseReadings.isNotEmpty) {
      final avg = glucoseReadings.map((r) => r.value).reduce((a, b) => a + b) / glucoseReadings.length;
      parts.add('Blood Glucose: Average ${avg.round()} mg/dL. '
          '${avg > 140 ? "Monitor closely and consult your provider." : "Within normal range."}');
    }

    return parts.join('\n');
  }

  /// Analyze trends and generate predictive alerts
  Future<List<HealthPrediction>> analyzeTrends(List<HealthReading> readings) async {
    final predictions = <HealthPrediction>[];

    // Group by type
    final grouped = <ReadingType, List<HealthReading>>{};
    for (final r in readings) {
      grouped.putIfAbsent(r.type, () => []).add(r);
    }

    for (final entry in grouped.entries) {
      if (entry.value.length < 5) continue;

      final values = entry.value.map((r) => r.value).toList();
      final n = values.length;
      final mean = values.reduce((a, b) => a + b) / n;
      final stdev = _stddev(values, mean);

      // Linear regression for trend
      double sumXY = 0, sumX2 = 0;
      final xMean = (n - 1) / 2;
      for (int i = 0; i < n; i++) {
        sumXY += (i - xMean) * (values[i] - mean);
        sumX2 += (i - xMean) * (i - xMean);
      }
      final slope = sumX2 != 0 ? sumXY / sumX2 : 0.0;

      // Forecast next 5 values
      final forecast = List.generate(5, (i) => mean + slope * (n + i));

      AlertSeverity severity = AlertSeverity.info;
      AlertTrend trend = AlertTrend.stable;
      String message = 'Your ${_typeName(entry.key)} readings are stable.';
      String recommendation = 'Continue your current routine.';

      if (slope > stdev * 0.1) {
        trend = AlertTrend.declining;
        severity = AlertSeverity.warning;
        message = 'Your ${_typeName(entry.key)} shows an upward trend.';
        recommendation = 'Monitor more frequently and consult your care team if it continues.';
      } else if (slope < -stdev * 0.1) {
        trend = AlertTrend.improving;
        severity = AlertSeverity.info;
        message = 'Your ${_typeName(entry.key)} is trending downward.';
        recommendation = 'This may indicate improvement. Keep up your healthy habits.';
      }

      final latest = values.last;
      final zScore = stdev > 0 ? (latest - mean).abs() / stdev : 0;
      if (zScore > 2) {
        severity = AlertSeverity.critical;
        message = 'Your latest ${_typeName(entry.key)} reading is significantly outside your normal range.';
        recommendation = 'Please contact your healthcare provider promptly.';
      }

      predictions.add(HealthPrediction(
        metric: _typeName(entry.key),
        severity: severity,
        trend: trend,
        message: message,
        recommendation: recommendation,
        confidence: (0.5 + n * 0.015).clamp(0.0, 0.95),
        forecast: forecast,
      ));
    }

    return predictions;
  }

  /// Generate smart medication reminders with context
  Future<String> generateMedicationReminder({
    required String medicationName,
    required String dosage,
    required String timeOfDay,
  }) async {
    final greetings = {
      'morning': 'Good morning! Time to start your day right.',
      'afternoon': 'Afternoon check-in!',
      'evening': 'Evening reminder for you.',
      'night': 'Before you rest tonight...',
    };

    final greeting = greetings[timeOfDay] ?? 'Reminder:';
    return '$greeting\n\nPlease take your $medicationName ($dosage).\n\n'
        'Tip: Take with a full glass of water and stay hydrated throughout the day.';
  }

  double _stddev(List<double> values, double mean) {
    final sumSq = values.fold<double>(0, (s, v) => s + (v - mean) * (v - mean));
    return (sumSq / values.length).abs();
  }

  String _typeName(ReadingType type) {
    switch (type) {
      case ReadingType.heartRate: return 'heart rate';
      case ReadingType.bloodPressure: return 'blood pressure';
      case ReadingType.glucose: return 'blood glucose';
      case ReadingType.oxygenSaturation: return 'oxygen saturation';
      case ReadingType.steps: return 'step count';
      case ReadingType.sleep: return 'sleep';
    }
  }
}
