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

## Getting Started

Follow these instructions to set up and run Nailchemy locally.

### Prerequisites

Before starting, make sure you have installed:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Dart SDK](https://dart.dev/get-dart) (included with Flutter)
- [Android Studio](https://developer.android.com/studio) or Visual Studio Code
- Android Emulator or a physical Android device
- A [Supabase](https://supabase.com/) account and project

### 1. Clone the Repository

```bash
git clone https://github.com/Keamo-Molefane/Nailchemy.git
cd Nailchemy
```

### 2. Install Dependencies

Download the Flutter packages required by the application:

```bash
flutter pub get
```

### 3. Run the Application

Before running the application, ensure that your Supabase configuration has been completed as described in the [Backend Configuration](#backend-configuration) section.

Connect an Android device or start an Android emulator, then execute:

```bash
flutter run
```

### 4. Build an APK

To generate an Android APK:

```bash
flutter build apk --release
```

The generated APK can be found at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### 5. Run Tests and Code Analysis

Run Flutter's static analysis:

```bash
flutter analyze
```

Run the project's automated tests:

```bash
flutter test
```

## Platform Compatibility

Nailchemy includes native Android functionality for appointment notifications and its home-screen widget. These features are implemented specifically for Android and may require additional implementation for other platforms.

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
