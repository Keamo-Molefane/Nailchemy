import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../models/appointment.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';
import '../widgets/appointment_card.dart';
import '../widgets/appointment_detail_sheet.dart';

bool _isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

class CalendarPage extends StatefulWidget {
  final Future<void> Function()? onDataChanged;

  const CalendarPage({super.key, this.onDataChanged});

  @override
  State<CalendarPage> createState() => CalendarPageState();
}

class CalendarPageState extends State<CalendarPage> {
  List<Appointment> _appointments = [];
  bool _loading = true;
  DateTime _selectedDate = DateTime.now();
  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);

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

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final datesWithAppointments = _appointments
        .map((a) => DateTime(a.dateTime.year, a.dateTime.month, a.dateTime.day))
        .toSet();

    final dayAppointments =
        _appointments
            .where((a) => _isSameDay(a.dateTime, _selectedDate))
            .toList()
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    return Column(
      children: [
        _MonthHeader(
          visibleMonth: _visibleMonth,
          onPrevious: () => _changeMonth(-1),
          onNext: () => _changeMonth(1),
        ),
        _MonthGrid(
          visibleMonth: _visibleMonth,
          selectedDate: _selectedDate,
          datesWithAppointments: datesWithAppointments,
          onDateSelected: (date) => setState(() => _selectedDate = date),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: dayAppointments.isEmpty
              ? const Center(
                  child: Text(
                    'No appointments on this day',
                    style: TextStyle(color: AppColors.slateBlue),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.only(top: 4, bottom: 100),
                  children: dayAppointments
                      .map(
                        (a) => AppointmentCard(
                          appointment: a,
                          onTap: () => _handleTap(a),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}

class _MonthHeader extends StatelessWidget {
  final DateTime visibleMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _MonthHeader({
    required this.visibleMonth,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final label =
        '${AppConstants.monthNames[visibleMonth.month - 1]} ${visibleMonth.year}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left, color: AppColors.deepMauve),
          ),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.deepPlum,
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right, color: AppColors.deepMauve),
          ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final DateTime visibleMonth;
  final DateTime selectedDate;
  final Set<DateTime> datesWithAppointments;
  final ValueChanged<DateTime> onDateSelected;

  const _MonthGrid({
    required this.visibleMonth,
    required this.selectedDate,
    required this.datesWithAppointments,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(
      visibleMonth.year,
      visibleMonth.month,
    );
    final firstWeekday = DateTime(
      visibleMonth.year,
      visibleMonth.month,
      1,
    ).weekday;
    final leadingBlanks = firstWeekday - 1;
    final totalCells = leadingBlanks + daysInMonth;
    final trailingBlanks = (7 - totalCells % 7) % 7;

    final today = DateTime.now();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            children: AppConstants.weekdayNames.map((name) {
              return Expanded(
                child: Center(
                  child: Text(
                    name.substring(0, 3),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateBlue,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 4),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < leadingBlanks; i++) const SizedBox.shrink(),
              for (var day = 1; day <= daysInMonth; day++)
                _DayCell(
                  date: DateTime(visibleMonth.year, visibleMonth.month, day),
                  isToday: _isSameDay(
                    DateTime(visibleMonth.year, visibleMonth.month, day),
                    today,
                  ),
                  isSelected: _isSameDay(
                    DateTime(visibleMonth.year, visibleMonth.month, day),
                    selectedDate,
                  ),
                  hasAppointments: datesWithAppointments.contains(
                    DateTime(visibleMonth.year, visibleMonth.month, day),
                  ),
                  onTap: () => onDateSelected(
                    DateTime(visibleMonth.year, visibleMonth.month, day),
                  ),
                ),
              for (var i = 0; i < trailingBlanks; i++) const SizedBox.shrink(),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final bool isSelected;
  final bool hasAppointments;
  final VoidCallback onTap;

  const _DayCell({
    required this.date,
    required this.isToday,
    required this.isSelected,
    required this.hasAppointments,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final showRing = !isSelected && (isToday || hasAppointments);

    return GestureDetector(
      onTap: onTap,
      child: Center(
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? AppColors.deepMauve : null,
            border: showRing
                ? Border.all(color: AppColors.deepMauve, width: 1.5)
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            '${date.day}',
            style: TextStyle(
              fontSize: 13,
              color: isSelected ? Colors.white : AppColors.deepPlum,
              fontWeight: (isSelected || isToday)
                  ? FontWeight.w700
                  : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
