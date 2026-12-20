import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/utils/formatters.dart';
import '../../../bookings/presentation/widgets/booking_sheet.dart';
import '../../data/models/station_model.dart';
import '../providers/station_providers.dart';

class StationDetailsScreen extends ConsumerWidget {
  const StationDetailsScreen({super.key, required this.stationId});

  final String stationId;

  Future<void> _openBookingSheet(
    BuildContext context,
    WidgetRef ref,
    Station station,
  ) async {
    final booked = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BookingSheet(station: station),
    );

    if (booked == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Booking request sent. Wait for provider approval.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final station = ref.watch(stationDetailsProvider(stationId));
    final availability = ref.watch(stationAvailabilityProvider(stationId));

    return Scaffold(
      appBar: AppBar(title: const Text('Station Details')),
      body: SafeArea(
        child: station.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(apiErrorMessage(error), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () =>
                        ref.invalidate(stationDetailsProvider(stationId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          data: (item) => SingleChildScrollView(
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
                            Container(
                              height: 46,
                              width: 46,
                              decoration: BoxDecoration(
                                color:
                                    AppColors.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.ev_station_rounded,
                                color: AppColors.secondary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.stationName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if ((item.address ?? '').isNotEmpty)
                          _DetailRow(
                            icon: Icons.location_on_outlined,
                            label: 'Address',
                            value: item.address!,
                          ),
                        _DetailRow(
                          icon: Icons.power_outlined,
                          label: 'Connector',
                          value: item.connectorType ?? '—',
                        ),
                        _DetailRow(
                          icon: Icons.bolt_rounded,
                          label: 'Power',
                          value: item.powerKw != null
                              ? '${item.powerKw} kW'
                              : '—',
                        ),
                        _DetailRow(
                          icon: Icons.currency_rupee_rounded,
                          label: 'Price',
                          value: item.pricePerKwh != null
                              ? '${formatRupees(item.pricePerKwh)} / kWh'
                              : 'Not set',
                        ),
                        _DetailRow(
                          icon: Icons.access_time_rounded,
                          label: 'Access',
                          value: item.accessType ?? '—',
                          isLast: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Availability Windows',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                availability.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, _) => Text(
                    apiErrorMessage(error),
                    style: theme.textTheme.bodySmall,
                  ),
                  data: (windows) {
                    if (windows.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'No availability windows published yet.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: windows
                          .map(
                            (window) => Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.schedule_rounded,
                                  color: AppColors.secondary,
                                ),
                                title: Text(
                                  '${formatDateTime(window.startTime)} → '
                                  '${formatTime(window.endTime)}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(window.status),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => _openBookingSheet(context, ref, item),
                  icon: const Icon(Icons.bolt_rounded),
                  label: const Text('Book Charging Slot'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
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
