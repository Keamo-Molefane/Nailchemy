import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../models/appointment.dart';
import '../services/database_service.dart';
import '../services/home_widget_service.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../widgets/appointment_card.dart';
import '../widgets/appointment_detail_sheet.dart';

String _formatFullDate(DateTime date) {
  final weekday = AppConstants.weekdayNames[date.weekday - 1];
  final month = AppConstants.monthNames[date.month - 1];
  return '$weekday, ${date.day} $month';
}

class HomePage extends StatefulWidget {
  final Future<void> Function()? onDataChanged;

  const HomePage({super.key, this.onDataChanged});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> with WidgetsBindingObserver {
  static const _nextUpPreviewCount = 3;

  late final String _greeting = AppConstants.randomGreeting();
  List<Appointment> _appointments = [];
  bool _loading = true;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refresh();
    // Re-check every minute so appointments whose time has passed drop out
    // of Next up even if nothing else changes.
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back to the app: fetch fresh data (it may be a new day).
    if (state == AppLifecycleState.resumed) refresh();
  }

  List<Appointment> get _upcoming {
    final now = DateTime.now();
    return _appointments.where((a) {
      return a.status == AppointmentStatus.upcoming && a.dateTime.isAfter(now);
    }).toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  Future<void> _openAllUpcoming() {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            _AllUpcomingPage(upcoming: () => _upcoming, onTap: _handleTap),
      ),
    );
  }

  Future<void> refresh() async {
    List<Appointment> appointments;
    try {
      appointments = await DatabaseService.instance.getAppointments();
      // Only on success, so going offline doesn't blank the widget.
      HomeWidgetService.sync(appointments);
      NotificationService.instance.reschedule(appointments);
    } catch (_) {
      appointments = [];
    }
    if (!mounted) return;
    setState(() {
      _appointments = appointments;
      _loading = false;
    });

    final pending = _pendingOpenId;
    if (pending != null) {
      _pendingOpenId = null;
      openAppointment(pending);
    }
  }

  String? _pendingOpenId;

  /// Opens an appointment's details, e.g. from a notification. Waits for the
  /// first load if the app has only just started.
  void openAppointment(String id) {
    if (_loading) {
      _pendingOpenId = id;
      return;
    }
    for (final a in _appointments) {
      if (a.id == id) {
        _handleTap(a);
        return;
      }
    }
  }

  Future<void> _handleTap(Appointment appointment) async {
    final change = await showAppointmentDetailSheet(context, appointment);
    if (change == null) return;

    final updated = appointment.withStatus(
      change.status,
      reason: change.reason,
    );

    setState(() {
      _appointments = [
        for (final a in _appointments)
          if (a.id == appointment.id) updated else a,
      ];
    });

    await DatabaseService.instance.updateAppointment(updated);
    if (widget.onDataChanged != null) {
      await widget.onDataChanged!();
    } else {
      refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final todayAppointments = _appointments.where((a) {
      final d = a.dateTime;
      return d.year == today.year &&
          d.month == today.month &&
          d.day == today.day;
    }).toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    final upcomingToday = todayAppointments
        .where((a) => a.status == AppointmentStatus.upcoming)
        .toList();

    final nextUpcoming = _upcoming;

    final revenue = todayAppointments
        .where((a) => a.status != AppointmentStatus.cancelled)
        .fold<int>(0, (sum, a) => sum + a.price);

    return Container(
      color: AppColors.homeBackground,
      child: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          children: [
            const Text(
              'Nailchemy',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Pacifico',
                fontSize: 40,
                color: AppColors.deepMauve,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _greeting,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.deepPlum,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _formatFullDate(today),
              style: const TextStyle(color: AppColors.slateBlue, fontSize: 15),
            ),
            const SizedBox(height: 20),
            if (todayAppointments.isNotEmpty) ...[
              Row(
                children: [
                  _SummaryChip(
                    icon: Icons.event_note,
                    label: '${todayAppointments.length} today',
                  ),
                  const SizedBox(width: 10),
                  _SummaryChip(
                    icon: Icons.payments_outlined,
                    label: 'R$revenue expected',
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            if (todayAppointments.isEmpty)
              const _EmptyState(message: 'No appointments today 💅🏽')
            else if (upcomingToday.isEmpty)
              const _EmptyState(message: "You're done for today! ✨")
            else
              ...todayAppointments.map(
                (a) =>
                    AppointmentCard(appointment: a, onTap: () => _handleTap(a)),
              ),
            if (nextUpcoming.isNotEmpty) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(child: _SectionTitle('Next up')),
                  if (nextUpcoming.length > _nextUpPreviewCount)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: _openAllUpcoming,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            'See all (${nextUpcoming.length})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.deepMauve,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              for (final a in nextUpcoming.take(_nextUpPreviewCount))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _NextUpStrip(
                    appointment: a,
                    onTap: () => _handleTap(a),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SummaryChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.dustyLavender.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.deepMauve),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.deepPlum,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.slateBlue,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;

  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.softBlush,
        borderRadius: BorderRadius.circular(20),
      ),
      alignment: Alignment.center,
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.deepPlum,
        ),
      ),
    );
  }
}

class _NextUpStrip extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback onTap;

  const _NextUpStrip({required this.appointment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dt = appointment.dateTime;
    final compactDate =
        '${dt.day} ${AppConstants.monthNames[dt.month - 1].substring(0, 3)}';
    final time = TimeOfDay.fromDateTime(dt).format(context);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.dustyLavender.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.arrow_forward_rounded,
              size: 16,
              color: AppColors.deepMauve,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$compactDate, $time · ${appointment.clientName}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.deepPlum,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllUpcomingPage extends StatefulWidget {
  final List<Appointment> Function() upcoming;
  final Future<void> Function(Appointment) onTap;

  const _AllUpcomingPage({required this.upcoming, required this.onTap});

  @override
  State<_AllUpcomingPage> createState() => _AllUpcomingPageState();
}

class _AllUpcomingPageState extends State<_AllUpcomingPage> {
  Future<void> _tap(Appointment a) async {
    await widget.onTap(a);
    // Pick up any status change made from the detail sheet.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = widget.upcoming();

    return Scaffold(
      backgroundColor: AppColors.homeBackground,
      appBar: AppBar(
        title: const Text('All upcoming'),
        backgroundColor: AppColors.homeBackground,
      ),
      body: upcoming.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: _EmptyState(message: 'Nothing coming up yet 💅🏽'),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              itemCount: upcoming.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) => _NextUpStrip(
                appointment: upcoming[i],
                onTap: () => _tap(upcoming[i]),
              ),
            ),
    );
  }
}
