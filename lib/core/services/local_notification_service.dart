import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'wita_reminder_helper.dart';

/// Kontrak layanan notifikasi lokal agar mudah diuji dan tidak diakses langsung oleh UI.
abstract class LocalNotificationService {
  Future<void> initialize();

  Future<void> scheduleInexact({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledAt,
  });

  Future<void> cancel(int id);

  Future<void> cancelAll();
}

/// Implementasi `flutter_local_notifications` dengan mode jadwal inexact.
class FlutterLocalNotificationService implements LocalNotificationService {
  FlutterLocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'ftkfo_agenda_reminders';
  static const String _channelName = 'Pengingat Agenda FTKfo';
  static const String _channelDescription =
      'Pengingat H-1 pukul 19.00 WITA dan 1 jam sebelum agenda dimulai';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  bool get _isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

  @override
  Future<void> initialize() async {
    WitaReminderHelper.ensureTimeZonesInitialized();
    if (_initialized || !_isSupportedPlatform) {
      _initialized = true;
      return;
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _plugin.initialize(settings);

    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
        ),
      );
      await androidPlugin?.requestNotificationsPermission();
    }

    _initialized = true;
  }

  @override
  Future<void> scheduleInexact({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledAt,
  }) async {
    if (!_isSupportedPlatform) return;
    if (!_initialized) {
      await initialize();
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduledAt,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  @override
  Future<void> cancel(int id) async {
    if (!_isSupportedPlatform) return;
    await _plugin.cancel(id);
  }

  @override
  Future<void> cancelAll() async {
    if (!_isSupportedPlatform) return;
    await _plugin.cancelAll();
  }
}
