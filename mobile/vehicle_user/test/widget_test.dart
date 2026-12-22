import 'package:flutter_test/flutter_test.dart';

import 'package:vehicle_user/core/utils/distance.dart';
import 'package:vehicle_user/features/stations/data/models/station_model.dart';
import 'package:vehicle_user/features/vehicles/data/models/vehicle_model.dart';

void main() {
  test('distanceKm returns zero for the same point', () {
    final value = distanceKm(
      fromLat: 18.5204,
      fromLng: 73.8567,
      toLat: 18.5204,
      toLng: 73.8567,
    );

    expect(value, closeTo(0, 0.001));
  });

  test('VehicleModel parses the API response', () {
    final vehicle = VehicleModel.fromJson({
      'id': 4,
      'vehicleType': 'CAR',
      'brand': 'Tata',
      'model': 'Nexon EV',
      'connectorType': 'CCS2',
    });

    expect(vehicle.title, 'Tata Nexon EV');
  });

  test('availability windows only contain fully covered bookings', () {
    final window = AvailabilityWindow(
      id: '1',
      stationId: '8',
      startTime: DateTime(2026, 12, 22, 10),
      endTime: DateTime(2026, 12, 22, 12),
      status: 'AVAILABLE',
    );

    expect(
      window.containsBooking(
        DateTime(2026, 12, 22, 10, 30),
        DateTime(2026, 12, 22, 11, 30),
      ),
      isTrue,
    );
    expect(
      window.containsBooking(
        DateTime(2026, 12, 22, 11),
        DateTime(2026, 12, 22, 12, 30),
      ),
      isFalse,
    );
    expect(
      AvailabilityWindow(
        id: '2',
        stationId: '8',
        startTime: window.startTime,
        endTime: window.endTime,
        status: 'BOOKED',
      ).containsBooking(window.startTime, window.endTime),
      isFalse,
    );
  });
}
