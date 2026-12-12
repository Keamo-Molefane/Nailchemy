import 'dart:math';

import '../models/appointment.dart';

class AppConstants {
  static const List<int> priceOptions = [120, 150, 180];

  static const List<String> nailLengthOptions = ['Short', 'Medium', 'Long'];

  // Notification timing.
  /// Day-before reminder goes out at this hour (24h clock) the evening before.
  static const int dayBeforeReminderHour = 19;
  static const Duration shortlyBeforeReminder = Duration(hours: 1);

  /// "Was this appointment completed?" prompt, this long after it starts.
  static const Duration afterAppointmentPrompt = Duration(hours: 2);

  /// The last one lets her type her own reason.
  static const List<String> cancellationReasons = [
    'Client cancelled',
    "Client didn't show",
    'Nailchemist cancelled',
    'Other',
  ];

  static const List<String> weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> greetings = [
    'Hi, Nailchemist 💅🏽 Ready to work your magic?',
    'Are you ready to create some magic? ✨',
    'Time to create a little magic. ✨',
    "Let's make some magic happen. 💅🏽✨✨",
    'Your canvas is waiting, Nailchemist. ✨',
    'Ready to bring another set to life?✨💅🏽',
    'Another day, another little masterpiece. 💅🏽',
    'Ready to create something beautiful?👩🏽‍🎨✨',
    'Another day, another set. 💅🏽✨',
    "Let's make some nails jealous. 😌💅🏽",
    'Time to make those nails unforgettable. 💅🏽🔥',
    'The nail chair is calling. 💅🏽',
    "Let's create something worth staring at. ✨",
    "Let's get those tips looking expensive. 💅🏽",
    'Another day of making hands look fabulous.💅🏽✨',
    "Let's turn ideas into sets. ✨",
    "You've got this, Nailchemist. 💅🏽",
    'Today is giving masterpiece. ✨',
    "Your creativity called. It's ready to work.👩🏽‍🎨🔥",
    'One appointment at a time, one masterpiece at a time.🎨💅🏽',
    'A new day, a fresh canvas. ✨',
    'A little planning, a little polish, a lot of magic.💅🏽✨',
    "Everything has its place. Now let's create.👩🏽‍🎨🎨✨",
  ];

  static String randomGreeting() {
    return greetings[Random().nextInt(greetings.length)];
  }

  static String statusLabel(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.upcoming:
        return 'Upcoming';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
    }
  }
}
