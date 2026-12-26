// lib/services/services.dart — All ElCare services (WEB + MOBILE FIXED)

import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:health/health.dart';
import 'package:http/http.dart' as http;
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

// ═════════════════════════════════════════════════════════════════════════════
// AUTH SERVICE
// ═════════════════════════════════════════════════════════════════════════════

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db   = FirebaseFirestore.instance;
  final _localAuth = LocalAuthentication();

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<ElCareUser> signUp({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  }) async {
    try {
      final c = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await c.user!.updateDisplayName(fullName);
      final user = ElCareUser(
        uid: c.user!.uid,
        email: email.trim(),
        fullName: fullName,
        role: role,
        createdAt: DateTime.now(),
      );
      await _db.collection('users').doc(user.uid).set(user.toMap());
      await c.user!.sendEmailVerification();
      return user;
    } on FirebaseAuthException catch (e) {
      throw _mapErr(e.code);
    }
  }

  Future<ElCareUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final c = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _saveBioCreds(c.user!.uid, email.trim());
      return await _fetchProfile(c.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw _mapErr(e.code);
    }
  }

  Future<bool> get isBiometricAvailable async {
    if (kIsWeb) return false;
    try {
      return await _localAuth.canCheckBiometrics &&
             await _localAuth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<ElCareUser?> signInWithBiometrics() async {
    if (kIsWeb) throw 'Biometric sign-in is not supported on web.';
    final ok = await _localAuth.authenticate(
      localizedReason: 'Sign in to ElCare with Face ID or fingerprint',
      options: const AuthenticationOptions(
        biometricOnly: true,
        stickyAuth: true,
      ),
    );
    if (!ok) return null;
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString('bio_uid');
    if (uid == null) throw 'No saved login. Please sign in with password first.';
    return await _fetchProfile(uid);
  }

  Future<void> _saveBioCreds(String uid, String email) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('bio_uid', uid);
    await p.setString('bio_email', email);
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapErr(e.code);
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<ElCareUser> _fetchProfile(String uid) async {
    final d = await _db.collection('users').doc(uid).get();
    if (!d.exists) throw 'Profile not found.';
    return ElCareUser.fromMap(d.data()!, uid);
  }

  Future<ElCareUser?> getCurrentUserProfile() async {
    final u = _auth.currentUser;
    if (u == null) return null;
    return await _fetchProfile(u.uid);
  }

  String _mapErr(String code) => switch (code) {
    'email-already-in-use'   => 'This email is already registered.',
    'invalid-email'          => 'Please enter a valid email address.',
    'weak-password'          => 'Password must be at least 6 characters.',
    'user-not-found' ||
    'wrong-password'  ||
    'invalid-credential'     => 'Incorrect email or password.',
    'too-many-requests'      => 'Too many attempts. Please wait a moment.',
    _                        => 'Something went wrong. Please try again.',
  };
}

// ═════════════════════════════════════════════════════════════════════════════
// NOTIFICATION SERVICE
// ═════════════════════════════════════════════════════════════════════════════

@pragma('vm:entry-point')
Future<void> onBackgroundMessage(RemoteMessage message) async {
  await NotificationService.instance.showLocalNotification(
    title: message.notification?.title ?? 'ElCare',
    body: message.notification?.body ?? '',
    type: message.data['type'] ?? 'general',
  );
}

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _fcm   = FirebaseMessaging.instance;
  final _local = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    // Request permission (works on web + mobile)
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      criticalAlert: !kIsWeb, // criticalAlert not supported on web
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) return;

    // Local notifications only on mobile — not supported on web
    if (!kIsWeb) {
      await _local.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
          ),
        ),
      );
    }

    // FCM token
    final token = await _fcm.getToken();
    if (token != null) await _saveToken(token);
    _fcm.onTokenRefresh.listen(_saveToken);

    // Topic subscriptions — NOT supported on web
    if (!kIsWeb) {
      await _fcm.subscribeToTopic('all_users');
    }

    // Foreground message handler
    FirebaseMessaging.onMessage.listen((m) => showLocalNotification(
      title: m.notification?.title ?? 'ElCare',
      body: m.notification?.body ?? '',
      type: m.data['type'] ?? 'general',
    ));

    // Background handler — not supported on web
    if (!kIsWeb) {
      FirebaseMessaging.onBackgroundMessage(onBackgroundMessage);
    }
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    String type = 'general',
  }) async {
    // Local notifications not supported on web
    if (kIsWeb) return;
    await _local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'elcare_$type',
          type.toUpperCase(),
          importance: type == 'sos' ? Importance.max : Importance.high,
          priority: type == 'sos' ? Priority.max : Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          interruptionLevel: type == 'sos'
              ? InterruptionLevel.critical
              : InterruptionLevel.active,
        ),
      ),
    );
  }

  Future<void> triggerSOSAlert({
    required String elderlyUid,
    required String elderlyName,
  }) async {
    await FirebaseFirestore.instance.collection('sos_alerts').add({
      'elderlyUid': elderlyUid,
      'elderlyName': elderlyName,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'active',
    });
  }

  Future<void> subscribeToElderlyAlerts(String uid) async {
    // Topic subscriptions not supported on web
    if (kIsWeb) return;
    await _fcm.subscribeToTopic('sos_$uid');
    await _fcm.subscribeToTopic('health_$uid');
  }

  Future<void> _saveToken(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update({
      'fcmToken': token,
      'fcmUpdatedAt': FieldValue.serverTimestamp(),
    });
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// HEALTH DATA SERVICE  (BLE)
// ═════════════════════════════════════════════════════════════════════════════

class HealthDataService {
  final _db = FirebaseFirestore.instance;
  StreamSubscription? _hrSub, _bpSub;
  BluetoothDevice? _hrDevice, _bpDevice;

  final _hrCtrl = StreamController<HealthReading>.broadcast();
  final _bpCtrl = StreamController<HealthReading>.broadcast();
  final _glCtrl = StreamController<HealthReading>.broadcast();

  Stream<HealthReading> get heartRateStream    => _hrCtrl.stream;
  Stream<HealthReading> get bloodPressureStream => _bpCtrl.stream;
  Stream<HealthReading> get glucoseStream       => _glCtrl.stream;

  Stream<List<ScanResult>> scanForDevices() {
    if (kIsWeb) return const Stream.empty();
    FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
    return FlutterBluePlus.scanResults;
  }

  void stopScan() {
    if (!kIsWeb) FlutterBluePlus.stopScan();
  }

  Future<void> connectHeartRateMonitor(BluetoothDevice device) async {
    if (kIsWeb) return;
    await device.connect();
    _hrDevice = device;
    final services = await device.discoverServices();
    for (final s in services) {
      if (!s.uuid.toString().startsWith('0000180d')) continue;
      for (final c in s.characteristics) {
        if (!c.uuid.toString().startsWith('00002a37')) continue;
        await c.setNotifyValue(true);
        _hrSub = c.onValueReceived.listen((data) {
          final hr = (data[0] & 0x01) == 0
              ? data[1]
              : (data[2] << 8) | data[1];
          final r = HealthReading(
            type: ReadingType.heartRate,
            value: hr.toDouble(),
            unit: 'bpm',
            timestamp: DateTime.now(),
          );
          _hrCtrl.add(r);
          _save(r);
        });
      }
    }
  }

  Future<List<HealthReading>> getReadingsForLast7Days(ReadingType type) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];
    final since = DateTime.now().subtract(const Duration(days: 7));
    final snap = await _db
        .collection('health_records')
        .where('uid', isEqualTo: uid)
        .where('type', isEqualTo: type.name)
        .where('timestamp', isGreaterThan: since.toIso8601String())
        .orderBy('timestamp')
        .get();
    return snap.docs.map((d) => HealthReading.fromMap(d.data())).toList();
  }

  Future<void> _save(HealthReading r) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _db.collection('health_records').add({
      ...r.toMap(),
      'uid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  void dispose() {
    _hrSub?.cancel();
    _bpSub?.cancel();
    _hrDevice?.disconnect();
    _bpDevice?.disconnect();
    _hrCtrl.close();
    _bpCtrl.close();
    _glCtrl.close();
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// AI CHAT SERVICE
// ═════════════════════════════════════════════════════════════════════════════

class AiChatService {
  // Replace with your Railway/Render URL after deploying backend/server.js
  static const _backendUrl = 'https://elcare-api.railway.app';

  static const _systemPrompt = '''
You are ElCare, a warm and caring AI companion for elderly people.
Speak simply and kindly. Use short sentences. Be patient and friendly.
If someone mentions pain, emergency, or feeling very unwell, tell them to call family or 911.
Never give medical diagnoses. Keep replies to 2-4 sentences.
''';

  final _db = FirebaseFirestore.instance;

  Stream<String> sendMessage({
    required String userMessage,
    required List<ChatMessage> history,
    String? userName,
  }) async* {
    final messages = history
        .where((m) => m.role != MessageRole.system)
        .map((m) => {'role': m.role.name, 'content': m.text})
        .toList()
      ..add({'role': 'user', 'content': userMessage});

    try {
      final req = http.Request('POST', Uri.parse('$_backendUrl/chat'))
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode({
          'messages': messages,
          'system': userName != null
              ? '$_systemPrompt\nUser\'s name: $userName.'
              : _systemPrompt,
          'stream': true,
        });

      final res = await req.send();
      if (res.statusCode != 200) throw 'Server error ${res.statusCode}';

      String buf = '';
      await for (final chunk in res.stream.transform(utf8.decoder)) {
        buf += chunk;
        final lines = buf.split('\n');
        buf = lines.last;
        for (final line in lines.sublist(0, lines.length - 1)) {
          if (!line.startsWith('data: ')) continue;
          final data = line.substring(6).trim();
          if (data == '[DONE]') return;
          try {
            final j = jsonDecode(data) as Map<String, dynamic>;
            final t = (j['delta'] as Map?)?.containsKey('text') == true
                ? j['delta']['text'] as String?
                : null;
            if (t != null && t.isNotEmpty) yield t;
          } catch (_) {}
        }
      }
    } catch (_) {
      yield 'I\'m having trouble connecting. Please try again in a moment.';
    }
  }

  Future<void> saveMessage(ChatMessage msg) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('ai_conversations')
        .add(msg.toMap());
  }

  Future<List<ChatMessage>> loadHistory({int limit = 20}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];
    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('ai_conversations')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();
    return snap.docs
        .map((d) => ChatMessage.fromMap(d.data()))
        .toList()
        .reversed
        .toList();
  }

  bool detectEmergency(String msg) {
    final l = msg.toLowerCase();
    return ['chest pain', 'can\'t breathe', 'stroke', 'fallen',
            'bleeding', 'call 911', 'help me'].any(l.contains);
  }

  bool detectDistress(String msg) {
    final l = msg.toLowerCase();
    return ['sad', 'lonely', 'alone', 'hopeless',
            'depressed', 'nobody', 'don\'t want'].any(l.contains);
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// WEARABLE SERVICE
// ═════════════════════════════════════════════════════════════════════════════

class FitbitConfig {
  static const clientId     = 'YOUR_FITBIT_CLIENT_ID';
  static const clientSecret = 'YOUR_FITBIT_CLIENT_SECRET';
  static const redirectUri  = 'elcare://fitbit-callback';
  static const scopes       = 'activity heartrate sleep profile';
}

class WearableService {
  final _health  = Health();
  final _storage = const FlutterSecureStorage();
  final _db      = FirebaseFirestore.instance;

  static const _types = [
    HealthDataType.HEART_RATE,
    HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
    HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
    HealthDataType.BLOOD_GLUCOSE,
    HealthDataType.STEPS,
    HealthDataType.SLEEP_ASLEEP,
  ];

  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    try {
      return await _health.requestAuthorization(
        _types,
        permissions: _types.map((_) => HealthDataAccess.READ).toList(),
      );
    } catch (_) {
      return false;
    }
  }

  Future<WearableSnapshot> fetchAppleHealth() async {
    if (kIsWeb) return WearableSnapshot(timestamp: DateTime.now(), source: WearableSource.manual);
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);

    final raw = await _health.getHealthDataFromTypes(
      startTime: midnight,
      endTime: now,
      types: _types,
    );

    final data = _health.removeDuplicates(raw);

    double? hr, sys, dia, gl;
    int steps = 0;
    double sleep = 0;

    for (final p in data) {
      final v = (p.value as NumericHealthValue).numericValue.toDouble();
      switch (p.type) {
        case HealthDataType.HEART_RATE:
          hr = v;
          break;
        case HealthDataType.BLOOD_PRESSURE_SYSTOLIC:
          sys = v;
          break;
        case HealthDataType.BLOOD_PRESSURE_DIASTOLIC:
          dia = v;
          break;
        case HealthDataType.BLOOD_GLUCOSE:
          gl = v * 18.0;
          break;
        case HealthDataType.STEPS:
          steps += v.toInt();
          break;
        case HealthDataType.SLEEP_ASLEEP:
          sleep += v / 60;
          break;
        default:
          break;
      }
    }

    final snap = WearableSnapshot(
      timestamp: now,
      source: WearableSource.appleHealth,
      heartRate: hr,
      systolic: sys,
      diastolic: dia,
      glucose: gl,
      steps: steps,
      sleepHours: sleep,
    );
    await _saveSnap(snap);
    return snap;
  }

  Future<void> launchFitbitAuth() async {
    final url = Uri.parse(
      'https://www.fitbit.com/oauth2/authorize'
      '?response_type=code'
      '&client_id=${FitbitConfig.clientId}'
      '&redirect_uri=${Uri.encodeComponent(FitbitConfig.redirectUri)}'
      '&scope=${Uri.encodeComponent(FitbitConfig.scopes)}',
    );
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> handleFitbitCallback(String code) async {
    final res = await http.post(
      Uri.parse('https://api.fitbit.com/oauth2/token'),
      headers: {
        'Authorization': 'Basic ${base64Encode(utf8.encode('${FitbitConfig.clientId}:${FitbitConfig.clientSecret}'))}',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'code': code,
        'grant_type': 'authorization_code',
        'redirect_uri': FitbitConfig.redirectUri,
      },
    );
    if (res.statusCode == 200) {
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      await _storage.write(key: 'fitbit_token',   value: j['access_token'] as String);
      await _storage.write(key: 'fitbit_refresh', value: j['refresh_token'] as String);
    }
  }

  Future<bool> get isFitbitConnected async {
    if (kIsWeb) return false;
    return await _storage.read(key: 'fitbit_token') != null;
  }

  Future<WearableSnapshot?> fetchBest() async {
    if (kIsWeb) return null;
    try {
      if (await requestPermissions()) return await fetchAppleHealth();
    } catch (_) {}
    return null;
  }

  Future<void> _saveSnap(WearableSnapshot s) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _db
        .collection('wearable_snapshots')
        .doc('${uid}_${s.timestamp.toIso8601String().split('T').first}')
        .set({'uid': uid, ...s.toMap()}, SetOptions(merge: true));
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// PREDICTIVE HEALTH SERVICE
// ═════════════════════════════════════════════════════════════════════════════

class PredictiveHealthService {
  final _db = FirebaseFirestore.instance;

  Stream<List<HealthPrediction>> watchPredictions() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _db
        .collection('health_predictions')
        .where('uid', isEqualTo: uid)
        .orderBy('generatedAt', descending: true)
        .limit(5)
        .snapshots()
        .map((s) => s.docs
            .map((d) => HealthPrediction.fromMap(d.data()))
            .toList());
  }

  Future<List<HealthPrediction>> getLatestPredictions() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];
    final s = await _db
        .collection('health_predictions')
        .where('uid', isEqualTo: uid)
        .orderBy('generatedAt', descending: true)
        .limit(10)
        .get();
    return s.docs.map((d) => HealthPrediction.fromMap(d.data())).toList();
  }

  List<HealthPrediction> analyzeLocal(List<HealthReading> readings) {
    if (readings.isEmpty) return [];
    final byType = <ReadingType, List<double>>{};
    for (final r in readings) {
      byType.putIfAbsent(r.type, () => []).add(r.value);
    }
    final out = <HealthPrediction>[];
    for (final entry in byType.entries) {
      final type = entry.key;
      final vals = entry.value;
      if (vals.length < 3) continue;

      final mean = vals.reduce((a, b) => a + b) / vals.length;
      final variance = vals
              .map((v) => (v - mean) * (v - mean))
              .reduce((a, b) => a + b) /
          vals.length;
      final sd = variance > 0 ? _sqrt(variance) : 0.0;
      final last = vals.last;
      final z = sd > 0 ? (last - mean).abs() / sd : 0.0;

      final fh = vals.sublist(0, vals.length ~/ 2);
      final sh = vals.sublist(vals.length ~/ 2);
      final fm = fh.reduce((a, b) => a + b) / fh.length;
      final sm = sh.reduce((a, b) => a + b) / sh.length;
      final delta = sm - fm;

      var trend = AlertTrend.stable;
      if (delta > 3) trend = AlertTrend.declining;
      else if (delta < -3) trend = AlertTrend.improving;

      var sev = AlertSeverity.info;
      if (type == ReadingType.bloodPressure) {
        if (last > 180) sev = AlertSeverity.critical;
        else if (last > 140) sev = AlertSeverity.warning;
      } else if (type == ReadingType.heartRate) {
        if (last > 120 || last < 40) sev = AlertSeverity.critical;
        else if (last > 100 || last < 55) sev = AlertSeverity.warning;
      } else if (type == ReadingType.glucose) {
        if (last > 250 || last < 54) sev = AlertSeverity.critical;
        else if (last > 180 || last < 70) sev = AlertSeverity.warning;
      }

      if (sev == AlertSeverity.info && trend == AlertTrend.stable) continue;

      out.add(HealthPrediction(
        metric: type,
        severity: sev,
        trend: trend,
        message: _msg(type, sev, trend, last),
        recommendation: _rec(type, sev),
        confidence: (0.5 + (z / 5).clamp(0.0, 0.45)),
        generatedAt: DateTime.now(),
        forecast: _forecast(vals),
      ));
    }
    return out;
  }

  String _msg(ReadingType t, AlertSeverity s, AlertTrend tr, double v) {
    final l = switch (t) {
      ReadingType.heartRate     => 'Heart rate',
      ReadingType.bloodPressure => 'Blood pressure',
      _                         => 'Glucose',
    };
    if (s == AlertSeverity.critical) return '$l is at ${v.round()} — outside safe range.';
    if (tr == AlertTrend.declining) return '$l has been trending higher this week.';
    if (tr == AlertTrend.improving) return '$l is improving — great progress!';
    return '$l shows an unusual pattern.';
  }

  String _rec(ReadingType t, AlertSeverity s) {
    if (s == AlertSeverity.critical) return switch (t) {
      ReadingType.heartRate     => 'Sit down. Press SOS if you feel unwell.',
      ReadingType.bloodPressure => 'Take medication and rest. Call your doctor.',
      _                         => 'Recheck. If still abnormal, call your doctor.',
    };
    return switch (t) {
      ReadingType.bloodPressure => 'Reduce salt and track daily.',
      ReadingType.heartRate     => 'Avoid caffeine and rest well.',
      _                         => 'Watch carbs and stay hydrated.',
    };
  }

  List<double> _forecast(List<double> vals) {
    final n = vals.length;
    final mx = (n - 1) / 2.0;
    final my = vals.reduce((a, b) => a + b) / n;
    double sxy = 0, sxx = 0;
    for (int i = 0; i < n; i++) {
      sxy += (i - mx) * (vals[i] - my);
      sxx += (i - mx) * (i - mx);
    }
    final slope = sxx != 0 ? sxy / sxx : 0.0;
    final intercept = my - slope * mx;
    return List.generate(7, (i) => intercept + slope * (n + i));
  }

  double _sqrt(double x) {
    double z = x;
    for (int i = 0; i < 20; i++) z = (z + x / z) / 2;
    return z;
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// REMINDER SERVICE
// ═════════════════════════════════════════════════════════════════════════════

class ReminderItem {
  final String id;
  final String title;
  final String subtitle;
  final String type; // medication, hydration, checkup, meal, activity
  bool done;
  final DateTime scheduledAt;

  ReminderItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.done,
    required this.scheduledAt,
  });

  factory ReminderItem.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ReminderItem(
      id: doc.id,
      title: d['title'] ?? '',
      subtitle: d['subtitle'] ?? '',
      type: d['type'] ?? 'medication',
      done: d['done'] ?? false,
      scheduledAt: (d['scheduledAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'subtitle': subtitle,
    'type': type,
    'done': done,
    'scheduledAt': Timestamp.fromDate(scheduledAt),
  };
}

class ReminderService {
  final _db = FirebaseFirestore.instance;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  CollectionReference get _col =>
      _db.collection('users').doc(_uid).collection('reminders');

  /// Stream of today's reminders, ordered by time.
  Stream<List<ReminderItem>> todayStream() {
    if (_uid == null) return const Stream.empty();
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    return _col
        .where('scheduledAt', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('scheduledAt', isLessThan: Timestamp.fromDate(end))
        .orderBy('scheduledAt')
        .snapshots()
        .map((snap) => snap.docs.map(ReminderItem.fromFirestore).toList());
  }

  /// Toggle done status.
  Future<void> toggleDone(String id, bool done) async {
    await _col.doc(id).update({
      'done': done,
      if (done) 'completedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Add a new reminder.
  Future<void> add(ReminderItem item) async {
    await _col.add(item.toMap());
  }

  /// Delete a reminder.
  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }

  /// Seed default medication reminders for today (call once if empty).
  Future<void> seedDefaults() async {
    if (_uid == null) return;
    final snap = await _col.limit(1).get();
    if (snap.docs.isNotEmpty) return; // Already has data

    final today = DateTime.now();
    final defaults = [
      ReminderItem(
        id: '', title: 'Metformin 500mg', subtitle: '8:00 AM · Breakfast',
        type: 'medication', done: false,
        scheduledAt: DateTime(today.year, today.month, today.day, 8),
      ),
      ReminderItem(
        id: '', title: 'Breakfast', subtitle: '8:30 AM · Low sugar',
        type: 'meal', done: false,
        scheduledAt: DateTime(today.year, today.month, today.day, 8, 30),
      ),
      ReminderItem(
        id: '', title: 'Hydration', subtitle: '10:00 AM · 1 glass',
        type: 'hydration', done: false,
        scheduledAt: DateTime(today.year, today.month, today.day, 10),
      ),
      ReminderItem(
        id: '', title: 'Lisinopril 10mg', subtitle: '12:30 PM · BP',
        type: 'medication', done: false,
        scheduledAt: DateTime(today.year, today.month, today.day, 12, 30),
      ),
      ReminderItem(
        id: '', title: 'BP check', subtitle: '3:00 PM · Log it',
        type: 'checkup', done: false,
        scheduledAt: DateTime(today.year, today.month, today.day, 15),
      ),
      ReminderItem(
        id: '', title: 'Aspirin 81mg', subtitle: '8:00 PM · Evening',
        type: 'medication', done: false,
        scheduledAt: DateTime(today.year, today.month, today.day, 20),
      ),
    ];
    for (final r in defaults) {
      await _col.add(r.toMap());
    }
  }
}
