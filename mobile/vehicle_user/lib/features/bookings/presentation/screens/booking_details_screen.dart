import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/utils/formatters.dart';
import '../../../stations/presentation/providers/station_providers.dart';
import '../../../vehicles/presentation/providers/vehicle_providers.dart';
import '../../data/models/booking_model.dart';
import '../providers/booking_providers.dart';

class BookingDetailsScreen extends ConsumerStatefulWidget {
  const BookingDetailsScreen({super.key, required this.booking});

  final BookingModel booking;

  @override
  ConsumerState<BookingDetailsScreen> createState() =>
      _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends ConsumerState<BookingDetailsScreen> {
  bool _working = false;

  void _message(String value) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> _cancelBooking() async {
    if (_working) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: const Text('This booking will be cancelled.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep Booking'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _working = true;
    });

    try {
      await ref.read(bookingApiProvider).cancelBooking(widget.booking.id);
      ref.invalidate(myBookingsProvider);
      _message('Booking cancelled.');
    } catch (error) {
      _message(apiErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _working = false;
        });
      }
    }
  }

  Future<void> _startSession() async {
    if (_working) return;

    setState(() {
      _working = true;
    });

    try {
      await ref.read(bookingApiProvider).startSession(widget.booking.id);
      ref.invalidate(mySessionsProvider);
      _message('Charging session started.');
    } catch (error) {
      _message(apiErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _working = false;
        });
      }
    }
  }

  Future<void> _completeSession(ChargingSessionModel session) async {
    if (_working) return;

    final controller = TextEditingController();
    final energy = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Complete Session'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Energy consumed (kWh)',
              hintText: '18.4',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = double.tryParse(controller.text.trim());
                if (value == null || value <= 0) return;
                Navigator.pop(dialogContext, value);
              },
              child: const Text('Complete'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (energy == null) return;

    setState(() {
      _working = true;
    });

    try {
      await ref.read(bookingApiProvider).completeSession(
            sessionId: session.id,
            energyConsumedKwh: energy,
          );
      ref.invalidate(mySessionsProvider);
      _message('Session completed.');
    } catch (error) {
      _message(apiErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _working = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final bookings = ref.watch(myBookingsProvider).asData?.value;
    final BookingModel booking = bookings?.firstWhere(
          (item) => item.id == widget.booking.id,
          orElse: () => widget.booking,
        ) ??
        widget.booking;

    final stationId = booking.stationId?.toString() ?? '';
    final station = stationId.isEmpty
        ? null
        : ref.watch(stationDetailsProvider(stationId)).asData?.value;

    final vehicles = ref.watch(myVehiclesProvider).asData?.value;
    final vehicle = vehicles?.where((item) => item.id == booking.vehicleId);
    final vehicleTitle =
        (vehicle != null && vehicle.isNotEmpty) ? vehicle.first.title : '—';

    final sessions = ref.watch(mySessionsProvider).asData?.value ?? const [];
    final bookingSessions =
        sessions.where((item) => item.bookingId == booking.id).toList();
    ChargingSessionModel? activeSession;
    for (final item in bookingSessions) {
      if (item.status == 'IN_PROGRESS') {
        activeSession = item;
      }
    }
    final completedSession = bookingSessions.isEmpty
        ? null
        : bookingSessions.last;

    final canCancel =
        booking.status == 'PENDING' || booking.status == 'CONFIRMED';
    final canStart = booking.status == 'CONFIRMED' && activeSession == null;

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              station?.stationName ??
                                  'Station #${booking.stationId ?? '-'}',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          StatusBadge(status: booking.status),
                        ],
                      ),
                      if ((station?.address ?? '').isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          station!.address!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _Row(
                        icon: Icons.schedule_rounded,
                        label: 'Time',
                        value: '${formatDateTime(booking.startTime)} → '
                            '${formatDateTime(booking.endTime)}',
                      ),
                      _Row(
                        icon: Icons.directions_car_outlined,
                        label: 'Vehicle',
                        value: vehicleTitle,
                      ),
                      _Row(
                        icon: Icons.currency_rupee_rounded,
                        label: 'Estimated Cost',
                        value: formatRupees(booking.estimatedCost),
                      ),
                      _Row(
                        icon: Icons.cloud_done_outlined,
                        label: 'Booking ID',
                        value: '#${booking.id}',
                      ),
                    ],
                  ),
                ),
              ),
              if (completedSession != null) ...[
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Charging Session',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Status',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            StatusBadge(status: completedSession.status),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (completedSession.actualStartTime != null)
                          Text(
                            'Started: ${formatDateTime(completedSession.actualStartTime!)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        if (completedSession.energyConsumedKwh != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'Energy: ${completedSession.energyConsumedKwh} kWh',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        if (completedSession.finalCost != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'Final cost: ${formatRupees(completedSession.finalCost)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              if (activeSession != null) ...[
                ElevatedButton.icon(
                  onPressed:
                      _working ? null : () => _completeSession(activeSession!),
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text('Complete Charging Session'),
                ),
                const SizedBox(height: 12),
              ],
              if (canStart) ...[
                ElevatedButton.icon(
                  onPressed: _working ? null : _startSession,
                  icon: const Icon(Icons.play_circle_outline_rounded),
                  label: const Text('Start Charging Session'),
                ),
                const SizedBox(height: 12),
              ],
              if (canCancel)
                OutlinedButton.icon(
                  onPressed: _working ? null : _cancelBooking,
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Cancel Booking'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(value, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
