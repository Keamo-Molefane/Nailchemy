# Nailchemy

**Your day, beautifully organized.**

Nailchemy is a Flutter-based appointment and business management application designed for nail technicians. It helps manage client appointments, track appointment statuses, organise supplies, and stay on top of daily bookings.

## Features

- **Appointment Management:** Create and manage appointments with client details, service descriptions, prices, nail lengths and appointment dates.
- **Appointment Tracking:** Organise appointments into Upcoming, Completed and Cancelled categories.
- **Calendar:** View and keep track of scheduled appointments.
- **Appointment History:** Review previous appointments and their statuses.
- **Cancellation Tracking:** Record reasons for cancelled appointments.
- **Supply Management:** Maintain a supply list, track purchased items and record prices.
- **Local Notifications:** Receive appointment reminders the day before, one hour before, and a follow-up notification after an appointment.
- **Android Home Screen Widget:** View upcoming appointment information directly from the Android home screen.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Application framework |
| Dart | Programming language |
| Supabase | Backend and database |
| Kotlin | Native Android widget implementation |
| Flutter Local Notifications | Appointment reminders |
| Timezone | Notification scheduling |

## Project Structure

```text
lib/
├── constants/
│   └── app_constants.dart
├── models/
│   ├── appointment.dart
│   └── supply_item.dart
├── pages/
│   ├── add_appointment_page.dart
│   ├── calendar_page.dart
│   ├── history_page.dart
│   ├── home_page.dart
│   └── supply_list_page.dart
├── services/
│   ├── database_service.dart
│   ├── home_widget_service.dart
│   ├── notification_service.dart
│   └── supply_list_service.dart
├── theme/
│   ├── app_colors.dart
│   └── app_theme.dart
├── widgets/
│   ├── appointment_card.dart
│   └── appointment_detail_sheet.dart
└── main.dart

assets/
├── fonts/
└── images/

android/
└── Native Android home screen widget implementation
```

## Backend Configuration

Nailchemy uses Supabase for storing appointment and supply information.

The application expects the following database tables:

**appointments**

- `id`
- `client_name`
- `price`
- `description`
- `nail_length`
- `date_time`
- `status`
- `cancellation_reason`

**supply_items**

- `id`
- `name`
- `is_checked`
- `price`
- `created_at`

To run the application with your own Supabase project:

1. Create a project on [Supabase](https://supabase.com/).
2. Configure the required database tables and columns.
3. Configure Row Level Security (RLS) policies appropriate to your deployment.
4. Update the Supabase project URL and publishable key in `lib/main.dart`.

**Security note:** Never expose your Supabase `service_role` key or other secret credentials in client-side code or public repositories. The publishable key is intended for client-side use, but your database must be protected with properly configured Row Level Security (RLS) policies.
