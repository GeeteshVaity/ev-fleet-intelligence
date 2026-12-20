import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/app_providers.dart';
import '../../data/models/vehicle_model.dart';
import '../../data/vehicle_api.dart';

final vehicleApiProvider = Provider<VehicleApi>((ref) {
  return VehicleApi(ref.watch(dioClientProvider).dio);
});

final myVehiclesProvider = FutureProvider<List<VehicleModel>>((ref) {
  return ref.watch(vehicleApiProvider).getVehicles();
});
