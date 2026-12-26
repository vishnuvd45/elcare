import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;

/// Schedules local notifications for medication reminders, hydration,
/// checkups and other recurring tasks from Firestore.
class SmartNotificationService {
  static final SmartNotificationService _instance =
      SmartNotificationService._();
  factory SmartNotificationService() => _instance;
  SmartNotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  final _db = FirebaseFirestore.instance;
  StreamSubscription? _sub;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;

    tz_data.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
  }

  /// Listen to today's reminders in Firestore and schedule local
  /// notifications for each pending item.
  void startWatching() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || kIsWeb) return;

    _sub?.cancel();
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));

    _sub = _db
        .collection('users')
        .doc(uid)
        .collection('reminders')
        .where('scheduledAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('scheduledAt', isLessThan: Timestamp.fromDate(end))
        .snapshots()
        .listen((snap) async {
      // Cancel all existing scheduled notifications
      await _plugin.cancelAll();

      for (final doc in snap.docs) {
        final d = doc.data();
        if (d['done'] == true) continue;

        final scheduled =
            (d['scheduledAt'] as Timestamp?)?.toDate() ?? DateTime.now();
        if (scheduled.isBefore(DateTime.now())) continue;

        final type = (d['type'] as String?) ?? 'medication';
        final title = (d['title'] as String?) ?? 'Reminder';

        await _scheduleNotification(
          id: doc.id.hashCode.abs() % 100000,
          title: _notificationTitle(type),
          body: title,
          scheduledAt: scheduled,
        );
      }
    }, onError: (e) {
      debugPrint('SmartNotification watch error: $e');
    });
  }

  String _notificationTitle(String type) {
    switch (type) {
      case 'medication':
        return '💊 Medication Reminder';
      case 'hydration':
        return '💧 Hydration Reminder';
      case 'checkup':
        return '🩺 Health Checkup';
      case 'meal':
        return '🍽️ Meal Reminder';
      case 'activity':
        return '🚶 Activity Reminder';
      default:
        return '🔔 ElCare Reminder';
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
  }) async {
    try {
      final tzTime = tz.TZDateTime.from(scheduledAt, tz.local);

      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tzTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'elcare_reminders',
            'Reminders',
            channelDescription: 'Medication and health reminders',
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: null,
      );
    } catch (e) {
      debugPrint('Failed to schedule notification: $e');
    }
  }

  /// Schedule a one-off reminder notification (from voice command, etc.)
  Future<void> scheduleQuickReminder({
    required String title,
    required Duration fromNow,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch % 100000;
    final scheduledAt = DateTime.now().add(fromNow);
    await _scheduleNotification(
      id: id,
      title: '🔔 Reminder',
      body: title,
      scheduledAt: scheduledAt,
    );
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
