import 'package:dio/dio.dart';

import 'models/vehicle_model.dart';

class VehicleApi {
  VehicleApi(this._dio);

  final Dio _dio;

  Future<List<VehicleModel>> getVehicles() async {
    final response = await _dio.get('/api/vehicles');

    if (response.data is! List) {
      throw const FormatException('Invalid vehicles response.');
    }

    return (response.data as List)
        .map((item) => VehicleModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList();
  }

  Future<VehicleModel> createVehicle(Map<String, dynamic> body) async {
    final response = await _dio.post('/api/vehicles', data: body);
    return VehicleModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<VehicleModel> updateVehicle(
    int vehicleId,
    Map<String, dynamic> body,
  ) async {
    final response = await _dio.put('/api/vehicles/$vehicleId', data: body);
    return VehicleModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<void> deleteVehicle(int vehicleId) async {
    await _dio.delete('/api/vehicles/$vehicleId');
  }
}
