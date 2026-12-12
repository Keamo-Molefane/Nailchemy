import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../models/appointment.dart';
import '../theme/app_colors.dart';

/// What the user chose in the detail sheet.
typedef StatusChange = ({AppointmentStatus status, String? reason});

/// Shows appointment details in a bottom sheet. If the appointment is
/// upcoming and [allowStatusChange] is true, offers Completed/Cancelled
/// actions (cancelling asks for a reason) and returns the choice, or null if
/// dismissed / read-only.
Future<StatusChange?> showAppointmentDetailSheet(
  BuildContext context,
  Appointment appointment, {
  bool allowStatusChange = true,
}) {
  return showModalBottomSheet<StatusChange>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.cream,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _DetailSheet(
      appointment: appointment,
      allowStatusChange: allowStatusChange,
    ),
  );
}

class _DetailSheet extends StatefulWidget {
  final Appointment appointment;
  final bool allowStatusChange;

  const _DetailSheet({
    required this.appointment,
    required this.allowStatusChange,
  });

  @override
  State<_DetailSheet> createState() => _DetailSheetState();
}

class _DetailSheetState extends State<_DetailSheet> {
  bool _choosingReason = false;
  String? _reason;
  final _otherController = TextEditingController();

  bool get _isOther => _reason == AppConstants.cancellationReasons.last;

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
  }

  void _confirmCancel() {
    final typed = _otherController.text.trim();
    final reason = _isOther && typed.isNotEmpty
        ? typed[0].toUpperCase() + typed.substring(1)
        : _reason;
    Navigator.pop<StatusChange>(context, (
      status: AppointmentStatus.cancelled,
      reason: reason,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final appointment = widget.appointment;
    final dt = appointment.dateTime;
    final dateLabel = '${dt.day}/${dt.month}/${dt.year}';
    final timeLabel = TimeOfDay.fromDateTime(dt).format(context);
    final reason = appointment.cancellationReason;

    return Padding(
      // Keep the "Other" text field above the keyboard.
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appointment.clientName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.deepPlum,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              AppConstants.statusLabel(appointment.status),
              style: TextStyle(
                color: AppColors.statusColor(appointment.status),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _DetailRow(label: 'Date', value: dateLabel),
            _DetailRow(label: 'Time', value: timeLabel),
            _DetailRow(label: 'Price', value: 'R${appointment.price}'),
            _DetailRow(label: 'Length', value: appointment.nailLength),
            _DetailRow(
              label: 'Design',
              value: appointment.description.isEmpty
                  ? '—'
                  : appointment.description,
            ),
            if (appointment.status == AppointmentStatus.cancelled &&
                reason != null &&
                reason.isNotEmpty)
              _DetailRow(label: 'Reason', value: reason),
            if (widget.allowStatusChange &&
                appointment.status == AppointmentStatus.upcoming) ...[
              const SizedBox(height: 24),
              if (_choosingReason) _buildReasonPicker() else _buildActions(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => setState(() => _choosingReason = true),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.deepMauve,
            ),
            onPressed: () => Navigator.pop<StatusChange>(context, (
              status: AppointmentStatus.completed,
              reason: null,
            )),
            child: const Text('Completed'),
          ),
        ),
      ],
    );
  }

  Widget _buildReasonPicker() {
    final canConfirm =
        _reason != null && (!_isOther || _otherController.text.trim().isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Why is it being cancelled?',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.slateBlue,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppConstants.cancellationReasons.map((r) {
            final selected = _reason == r;
            return ChoiceChip(
              label: Text(r),
              selected: selected,
              selectedColor: AppColors.deepMauve,
              checkmarkColor: AppColors.softBlush,
              labelStyle: TextStyle(
                color: selected ? Colors.white : AppColors.deepPlum,
              ),
              onSelected: (_) => setState(() => _reason = r),
            );
          }).toList(),
        ),
        if (_isOther) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _otherController,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Reason'),
            onChanged: (_) => setState(() {}),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() {
                  _choosingReason = false;
                  _reason = null;
                  _otherController.clear();
                }),
                child: const Text('Back'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepMauve,
                ),
                onPressed: canConfirm ? _confirmCancel : null,
                child: const Text('Cancel appointment'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.slateBlue),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.deepPlum),
            ),
          ),
        ],
      ),
    );
  }
}
