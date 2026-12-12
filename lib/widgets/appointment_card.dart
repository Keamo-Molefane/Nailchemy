import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../models/appointment.dart';
import '../theme/app_colors.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback? onTap;
  final bool showDate;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onTap,
    this.showDate = false,
  });

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(appointment.dateTime).format(context);
    final datePrefix = showDate
        ? '${appointment.dateTime.day}/${appointment.dateTime.month}/${appointment.dateTime.year} · '
        : '';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: AppColors.softBlush,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.dustyLavender.withValues(alpha: 0.4)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      appointment.clientName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: AppColors.deepPlum,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusChip(status: appointment.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '$datePrefix$time · ${appointment.nailLength}',
                style: const TextStyle(
                  color: AppColors.slateBlue,
                  fontSize: 13,
                ),
              ),
              if (appointment.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  appointment.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.deepPlum),
                ),
              ],
              if (appointment.status == AppointmentStatus.cancelled &&
                  (appointment.cancellationReason ?? '').isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  appointment.cancellationReason!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    fontSize: 13,
                    color: AppColors.slateBlue,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Text(
                'R${appointment.price}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.deepMauve,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final AppointmentStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        AppConstants.statusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
