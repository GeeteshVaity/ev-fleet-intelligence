import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/utils/formatters.dart';
import '../../../stations/data/models/station_model.dart';
import '../../../stations/presentation/providers/station_providers.dart';
import '../../../vehicles/presentation/providers/vehicle_providers.dart';
import '../providers/booking_providers.dart';

class BookingSheet extends ConsumerStatefulWidget {
  const BookingSheet({super.key, required this.station});

  final Station station;

  @override
  ConsumerState<BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends ConsumerState<BookingSheet> {
  int? _vehicleId;
  DateTime? _startTime;
  DateTime? _endTime;
  bool _submitting = false;

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );

    if (date == null || !mounted) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );

    if (time == null) return null;

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  double? get _estimatedCost {
    final price = widget.station.pricePerKwh;
    final start = _startTime;
    final end = _endTime;

    if (price == null || start == null || end == null || !end.isAfter(start)) {
      return null;
    }

    final hours = end.difference(start).inMinutes / 60.0;
    return price * hours;
  }

  Future<void> _submit() async {
    if (_submitting) return;

    final vehicleId = _vehicleId;
    final start = _startTime;
    final end = _endTime;

    if (vehicleId == null) {
      _message('Please select a vehicle.');
      return;
    }

    if (start == null || end == null) {
      _message('Please select the start and end time.');
      return;
    }

    if (!end.isAfter(start)) {
      _message('End time must be after the start time.');
      return;
    }

    if (!start.isAfter(DateTime.now())) {
      _message('Start time must be in the future.');
      return;
    }

    final windows =
        ref
            .read(stationAvailabilityProvider(widget.station.id))
            .asData
            ?.value ??
        const <AvailabilityWindow>[];
    if (!windows.any((window) => window.containsBooking(start, end))) {
      _message('Choose a time range inside an available station window.');
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      await ref
          .read(bookingApiProvider)
          .createBooking(
            vehicleId: vehicleId,
            stationId: widget.station.id,
            startTime: start,
            endTime: end,
          );

      ref.invalidate(myBookingsProvider);

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
      });
      _message(apiErrorMessage(error));
    }
  }

  void _message(String value) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final vehicles = ref.watch(myVehiclesProvider);
    final availability = ref.watch(
      stationAvailabilityProvider(widget.station.id),
    );

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Book a Charging Slot',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.station.stationName,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Text('Vehicle', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            vehicles.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              ),
              error: (error, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    apiErrorMessage(error),
                    style: theme.textTheme.bodySmall,
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(myVehiclesProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Add a vehicle first from the Vehicles tab.',
                    ),
                  );
                }

                return DropdownButtonFormField<int>(
                  initialValue: _vehicleId,
                  items: items
                      .map(
                        (vehicle) => DropdownMenuItem(
                          value: vehicle.id,
                          child: Text(
                            vehicle.title,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _vehicleId = value;
                    });
                  },
                  decoration: const InputDecoration(
                    hintText: 'Select your vehicle',
                    prefixIcon: Icon(Icons.directions_car_outlined),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            Text('Available time windows', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            availability.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    apiErrorMessage(error),
                    style: theme.textTheme.bodySmall,
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(
                      stationAvailabilityProvider(widget.station.id),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
              data: (windows) {
                final available = windows
                    .where(
                      (window) =>
                          window.status.toUpperCase() == 'AVAILABLE' &&
                          window.endTime.isAfter(DateTime.now()),
                    )
                    .toList();

                if (available.isEmpty) {
                  return Text(
                    'This station has no upcoming availability windows.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: available.map((window) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: OutlinedButton(
                        onPressed: () {
                          final now = DateTime.now();
                          setState(() {
                            _startTime = window.startTime.isAfter(now)
                                ? window.startTime
                                : now;
                            _endTime = window.endTime;
                          });
                        },
                        child: Text(
                          '${formatDateTime(window.startTime)} – '
                          '${formatDateTime(window.endTime)}',
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 18),
            Text('Start Time', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            _DateTimeTile(
              value: _startTime,
              hint: 'Select start time',
              onTap: () async {
                final picked = await _pickDateTime(
                  _startTime ?? DateTime.now().add(const Duration(hours: 1)),
                );
                if (picked != null) {
                  setState(() {
                    _startTime = picked;
                    if (_endTime == null ||
                        _endTime!.isBefore(
                          picked.add(const Duration(hours: 1)),
                        )) {
                      _endTime = picked.add(const Duration(hours: 1));
                    }
                  });
                }
              },
            ),
            const SizedBox(height: 18),
            Text('End Time', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            _DateTimeTile(
              value: _endTime,
              hint: 'Select end time',
              onTap: () async {
                final base =
                    _startTime?.add(const Duration(hours: 1)) ??
                    DateTime.now().add(const Duration(hours: 2));
                final picked = await _pickDateTime(_endTime ?? base);
                if (picked != null) {
                  setState(() {
                    _endTime = picked;
                  });
                }
              },
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Estimated Cost', style: theme.textTheme.labelLarge),
                  Text(
                    formatRupees(_estimatedCost),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Send Booking Request'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateTimeTile extends StatelessWidget {
  const _DateTimeTile({
    required this.value,
    required this.hint,
    required this.onTap,
  });

  final DateTime? value;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: InputDecorator(
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.event_outlined),
        ),
        child: Text(
          value == null ? hint : formatDateTime(value!),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: value == null
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
