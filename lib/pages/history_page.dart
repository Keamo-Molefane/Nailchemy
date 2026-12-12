import 'package:flutter/material.dart';

import '../models/appointment.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';
import '../widgets/appointment_card.dart';
import '../widgets/appointment_detail_sheet.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => HistoryPageState();
}

class HistoryPageState extends State<HistoryPage> {
  List<Appointment> _appointments = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    List<Appointment> appointments;
    try {
      appointments = await DatabaseService.instance.getAppointments();
    } catch (_) {
      appointments = [];
    }
    if (!mounted) return;
    setState(() {
      _appointments = appointments;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final past = _appointments.where((a) {
      return a.status == AppointmentStatus.completed ||
          a.status == AppointmentStatus.cancelled;
    }).toList()..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    if (past.isEmpty) {
      return const Center(
        child: Text(
          'No past appointments yet',
          style: TextStyle(color: AppColors.slateBlue),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 100),
      children: past
          .map(
            (a) => AppointmentCard(
              appointment: a,
              showDate: true,
              onTap: () => showAppointmentDetailSheet(
                context,
                a,
                allowStatusChange: false,
              ),
            ),
          )
          .toList(),
    );
  }
}
