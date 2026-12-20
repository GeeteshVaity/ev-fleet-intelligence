import 'package:flutter_test/flutter_test.dart';

import 'package:vehicle_user/core/utils/distance.dart';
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
}
