// lib/models/models.dart  — All ElCare data models in one file

// ─── User ─────────────────────────────────────────────────────────────────────

enum UserRole { elderly, family, caregiver }

class ElCareUser {
  final String uid, email, fullName;
  final UserRole role;
  final DateTime createdAt;
  final String? linkedElderlyUid;

  const ElCareUser({required this.uid, required this.email, required this.fullName,
    required this.role, required this.createdAt, this.linkedElderlyUid});

  String get roleLabel => switch (role) {
    UserRole.elderly => 'Elderly', UserRole.family => 'Family Member', UserRole.caregiver => 'Caregiver',
  };

  factory ElCareUser.fromMap(Map<String, dynamic> m, String uid) => ElCareUser(
    uid: uid, email: m['email'] as String, fullName: m['fullName'] as String,
    role: UserRole.values.firstWhere((r) => r.name == m['role'], orElse: () => UserRole.elderly),
    createdAt: DateTime.parse(m['createdAt'] as String),
    linkedElderlyUid: m['linkedElderlyUid'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'uid': uid, 'email': email, 'fullName': fullName, 'role': role.name,
    'createdAt': createdAt.toIso8601String(),
    if (linkedElderlyUid != null) 'linkedElderlyUid': linkedElderlyUid,
  };
}

// ─── Health Reading ───────────────────────────────────────────────────────────

enum ReadingType { heartRate, bloodPressure, glucose, oxygenSat, steps, sleep }
enum HealthStatus { normal, warning, critical }

class HealthReading {
  final ReadingType type;
  final double value;
  final double? secondaryValue;
  final String unit;
  final DateTime timestamp;
  final HealthStatus status;

  HealthReading({required this.type, required this.value, required this.unit,
    required this.timestamp, this.secondaryValue, HealthStatus? status})
      : status = status ?? _autoStatus(type, value);

  static HealthStatus _autoStatus(ReadingType type, double value) => switch (type) {
    ReadingType.heartRate => value < 40 || value > 120 ? HealthStatus.critical
        : value < 55 || value > 100 ? HealthStatus.warning : HealthStatus.normal,
    ReadingType.bloodPressure => value > 180 ? HealthStatus.critical
        : value > 140 ? HealthStatus.warning : HealthStatus.normal,
    ReadingType.glucose => value > 250 || value < 54 ? HealthStatus.critical
        : value > 180 || value < 70 ? HealthStatus.warning : HealthStatus.normal,
    ReadingType.oxygenSat => value < 90 ? HealthStatus.critical
        : value < 94 ? HealthStatus.warning : HealthStatus.normal,
    _ => HealthStatus.normal,
  };

  String get displayValue => type == ReadingType.bloodPressure && secondaryValue != null
      ? '${value.round()}/${secondaryValue!.round()}' : value.round().toString();

  String get typeLabel => switch (type) {
    ReadingType.heartRate => 'Heart Rate', ReadingType.bloodPressure => 'Blood Pressure',
    ReadingType.glucose => 'Glucose', ReadingType.oxygenSat => 'Oxygen Sat.',
    ReadingType.steps => 'Steps', ReadingType.sleep => 'Sleep',
  };

  Map<String, dynamic> toMap() => {'type': type.name, 'value': value,
    if (secondaryValue != null) 'secondaryValue': secondaryValue,
    'unit': unit, 'timestamp': timestamp.toIso8601String(), 'status': status.name};

  factory HealthReading.fromMap(Map<String, dynamic> m) => HealthReading(
    type: ReadingType.values.firstWhere((t) => t.name == m['type']),
    value: (m['value'] as num).toDouble(),
    secondaryValue: m['secondaryValue'] != null ? (m['secondaryValue'] as num).toDouble() : null,
    unit: m['unit'] as String, timestamp: DateTime.parse(m['timestamp'] as String),
    status: HealthStatus.values.firstWhere((s) => s.name == (m['status'] ?? 'normal'), orElse: () => HealthStatus.normal),
  );
}

// ─── Chat Message ─────────────────────────────────────────────────────────────

enum MessageRole { user, assistant, system }

class ChatMessage {
  final String id, text;
  final MessageRole role;
  final DateTime timestamp;
  final bool isStreaming;

  const ChatMessage({required this.id, required this.text, required this.role,
    required this.timestamp, this.isStreaming = false});

  ChatMessage copyWith({String? text, bool? isStreaming}) =>
      ChatMessage(id: id, text: text ?? this.text, role: role,
          timestamp: timestamp, isStreaming: isStreaming ?? this.isStreaming);

  factory ChatMessage.user(String text) => ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(), text: text,
      role: MessageRole.user, timestamp: DateTime.now());

  factory ChatMessage.assistant(String text, {bool streaming = false}) => ChatMessage(
      id: '${DateTime.now().millisecondsSinceEpoch}_ai', text: text,
      role: MessageRole.assistant, timestamp: DateTime.now(), isStreaming: streaming);

  Map<String, dynamic> toMap() => {'id': id, 'text': text, 'role': role.name,
    'timestamp': timestamp.toIso8601String()};

  factory ChatMessage.fromMap(Map<String, dynamic> m) => ChatMessage(
      id: m['id'] as String, text: m['text'] as String,
      role: MessageRole.values.firstWhere((r) => r.name == m['role']),
      timestamp: DateTime.parse(m['timestamp'] as String));
}

// ─── Health Prediction ────────────────────────────────────────────────────────

enum AlertSeverity { info, warning, critical }
enum AlertTrend { improving, stable, declining, critical }

class HealthPrediction {
  final ReadingType metric;
  final AlertSeverity severity;
  final AlertTrend trend;
  final String message, recommendation;
  final double confidence;
  final DateTime generatedAt;
  final List<double> forecast;

  const HealthPrediction({required this.metric, required this.severity,
    required this.trend, required this.message, required this.recommendation,
    required this.confidence, required this.generatedAt, required this.forecast});

  String get trendIcon => switch (trend) {
    AlertTrend.improving => '↗', AlertTrend.stable => '→',
    AlertTrend.declining => '↘', AlertTrend.critical => '⚠',
  };

  factory HealthPrediction.fromMap(Map<String, dynamic> m) => HealthPrediction(
    metric: ReadingType.values.firstWhere((t) => t.name == m['metric'], orElse: () => ReadingType.heartRate),
    severity: AlertSeverity.values.firstWhere((s) => s.name == m['severity'], orElse: () => AlertSeverity.info),
    trend: AlertTrend.values.firstWhere((t) => t.name == m['trend'], orElse: () => AlertTrend.stable),
    message: m['message'] as String, recommendation: m['recommendation'] as String,
    confidence: (m['confidence'] as num).toDouble(),
    generatedAt: DateTime.parse(m['generatedAt'] as String),
    forecast: (m['forecast'] as List<dynamic>).map((v) => (v as num).toDouble()).toList(),
  );
}

// ─── Wearable Snapshot ────────────────────────────────────────────────────────

enum WearableSource { appleHealth, googleFit, fitbit, manual }

class WearableSnapshot {
  final DateTime timestamp;
  final double? heartRate, systolic, diastolic, glucose, oxygenSat;
  final int steps;
  final double sleepHours;
  final WearableSource source;

  const WearableSnapshot({required this.timestamp, required this.source,
    this.heartRate, this.systolic, this.diastolic, this.glucose,
    this.steps = 0, this.sleepHours = 0, this.oxygenSat});

  Map<String, dynamic> toMap() => {
    'timestamp': timestamp.toIso8601String(), 'source': source.name,
    if (heartRate != null) 'heartRate': heartRate,
    if (systolic != null) 'systolic': systolic,
    if (diastolic != null) 'diastolic': diastolic,
    if (glucose != null) 'glucose': glucose,
    'steps': steps, 'sleepHours': sleepHours,
    if (oxygenSat != null) 'oxygenSat': oxygenSat,
  };
}
