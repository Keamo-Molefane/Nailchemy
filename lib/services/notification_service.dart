import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../constants/app_constants.dart';
import '../models/appointment.dart';

/// Appointment reminders: the evening before, shortly before, and a
/// "Was this appointment completed?" prompt afterwards.
///
/// Everything is rescheduled from scratch whenever the app loads
/// appointments, so edits, completions and cancellations are always
/// reflected without tracking individual changes.
class NotificationService {
  static final NotificationService instance = NotificationService._internal();

  NotificationService._internal();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Set when the user taps an after-appointment prompt: the id of the
  /// appointment to ask about. The app listens and opens its detail sheet.
  final checkAppointmentId = ValueNotifier<String?>(null);

  static const _checkPrefix = 'check:';

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'appointments',
      'Appointment reminders',
      channelDescription: 'Reminders before and after your appointments',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFF68445F),
    ),
  );

  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> init() async {
    if (!_supported || _ready) return;
    try {
      tzdata.initializeTimeZones();

      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (r) => _handleTap(r.payload),
      );

      // App opened by tapping a notification while it was closed.
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _handleTap(launch!.notificationResponse?.payload);
      }

      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();

      _ready = true;
    } catch (_) {
      // Reminders are a helper; the app must still work without them.
    }
  }

  void _handleTap(String? payload) {
    if (payload != null && payload.startsWith(_checkPrefix)) {
      checkAppointmentId.value = payload.substring(_checkPrefix.length);
    }
  }

  Future<void> reschedule(List<Appointment> appointments) async {
    if (!_ready) return;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final exact = await android?.canScheduleExactNotifications() ?? false;
      final mode = exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

      // Clears scheduled ones only; anything already showing stays.
      await _plugin.cancelAllPendingNotifications();

      final now = DateTime.now();
      for (final a in appointments) {
        if (a.status != AppointmentStatus.upcoming) continue;

        final dt = a.dateTime;
        final time = _formatTime(dt);
        final base = (a.id.hashCode & 0x0FFFFFFF) * 3;

        final dayBefore = DateTime(
          dt.year,
          dt.month,
          dt.day - 1,
          AppConstants.dayBeforeReminderHour,
        );
        final shortlyBefore = dt.subtract(AppConstants.shortlyBeforeReminder);
        final after = dt.add(AppConstants.afterAppointmentPrompt);

        Future<void> schedule(
          int offset,
          DateTime when,
          String title,
          String body, {
          String? payload,
        }) async {
          if (!when.isAfter(now)) return;
          await _plugin.zonedSchedule(
            id: base + offset,
            // An absolute moment, so UTC avoids needing the device timezone.
            scheduledDate: tz.TZDateTime.from(when, tz.UTC),
            notificationDetails: _details,
            androidScheduleMode: mode,
            title: title,
            body: body,
            payload: payload,
          );
        }

        final details = a.description.isEmpty ? '' : ' · ${a.description}';
        await schedule(
          0,
          dayBefore,
          'Tomorrow: ${a.clientName} at $time 💅🏽',
          'R${a.price} · ${a.nailLength}$details',
        );
        await schedule(
          1,
          shortlyBefore,
          '${a.clientName} is coming at $time ✨',
          'Time to set up your station, Nailchemist.$details',
        );
        await schedule(
          2,
          after,
          'Was this appointment completed?',
          '${a.clientName} at $time. Tap to mark it Completed or Cancelled.',
          payload: '$_checkPrefix${a.id}',
        );
      }
    } catch (_) {
      // Never let scheduling break loading appointments.
    }
  }

  static String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
