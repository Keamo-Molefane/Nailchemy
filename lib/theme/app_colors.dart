import 'package:flutter/material.dart';

import '../models/appointment.dart';

class AppColors {
  static const deepMauve = Color(0xFF68445F);
  static const dustyLavender = Color(0xFFB9A5C5);
  static const softBlush = Color(0xFFF7F1F5);
  static const cream = Color(0xFFFFFDFC);
  static const periwinkleBlue = Color(0xFF7C9CCF);
  static const slateBlue = Color(0xFF526A91);
  static const deepPlum = Color(0xFF30252E);

  /// A light mauve tint for the home screen background, derived from
  /// [deepMauve] rather than a new hardcoded brand color.
  static final Color homeBackground = Color.lerp(deepMauve, cream, 0.88)!;

  static Color statusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.upcoming:
        return periwinkleBlue;
      case AppointmentStatus.completed:
        return deepMauve;
      case AppointmentStatus.cancelled:
        return dustyLavender;
    }
  }
}
