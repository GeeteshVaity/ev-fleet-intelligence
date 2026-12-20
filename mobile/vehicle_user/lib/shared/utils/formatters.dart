import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

String two(int value) => value.toString().padLeft(2, '0');

String formatDateTime(DateTime value) {
  final local = value.toLocal();
  final month = _months[local.month - 1];
  return '${local.day} $month ${local.year}, ${two(local.hour)}:${two(local.minute)}';
}

String formatTime(DateTime value) {
  final local = value.toLocal();
  return '${two(local.hour)}:${two(local.minute)}';
}

String formatRupees(double? value) {
  if (value == null) return '—';
  return '₹${value.toStringAsFixed(2)}';
}

String statusLabel(String status) {
  switch (status.toUpperCase()) {
    case 'PENDING':
      return 'Pending';
    case 'CONFIRMED':
      return 'Confirmed';
    case 'REJECTED':
      return 'Rejected';
    case 'CANCELLED':
      return 'Cancelled';
    case 'IN_PROGRESS':
      return 'In Progress';
    case 'COMPLETED':
      return 'Completed';
    default:
      return status;
  }
}

Color statusColor(String status) {
  switch (status.toUpperCase()) {
    case 'PENDING':
      return AppColors.warning;
    case 'CONFIRMED':
      return AppColors.info;
    case 'IN_PROGRESS':
      return AppColors.secondary;
    case 'COMPLETED':
      return AppColors.success;
    case 'REJECTED':
      return AppColors.error;
    case 'CANCELLED':
      return AppColors.neutral500;
    default:
      return AppColors.neutral500;
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        statusLabel(status).toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.4,
            ),
      ),
    );
  }
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
