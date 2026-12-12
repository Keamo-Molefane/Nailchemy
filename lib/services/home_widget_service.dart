import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/appointment.dart';

/// Pushes appointment data to the Android home-screen widget.
///
/// The widget works out "today", "done for today" and "next up" itself from
/// this data, so it stays correct as the day goes by without the app open.
class HomeWidgetService {
  static const _channel = MethodChannel('nailchemy/home_widget');

  static Future<void> sync(List<Appointment> appointments) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);

    // Everything from today onwards; the widget doesn't need history.
    final relevant = appointments
        .where((a) => !a.dateTime.isBefore(startOfToday))
        .map(
          (a) => {
            'client': a.clientName,
            'price': a.price,
            'description': a.description,
            'length': a.nailLength,
            'time': a.dateTime.millisecondsSinceEpoch,
            'status': a.status.name,
          },
        )
        .toList();

    try {
      await _channel.invokeMethod('update', jsonEncode(relevant));
    } catch (_) {
      // The widget is a nice-to-have; never let it break the app.
    }
  }
}
