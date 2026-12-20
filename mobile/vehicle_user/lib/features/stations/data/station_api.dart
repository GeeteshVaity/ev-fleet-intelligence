import 'package:dio/dio.dart';

import 'models/station_model.dart';

class StationApi {
  StationApi(this._dio);

  final Dio _dio;

  Future<List<Station>> getNearbyStations({
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) async {
    final response = await _dio.get(
      '/api/stations/nearby',
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'radiusKm': radiusKm,
      },
    );

    if (response.data is! List) {
      throw const FormatException('Invalid stations response.');
    }

    return (response.data as List)
        .map((item) => Station.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<Station> getStation(String stationId) async {
    final response = await _dio.get('/api/stations/$stationId');
    return Station.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<List<AvailabilityWindow>> getAvailability(String stationId) async {
    final response = await _dio.get('/api/stations/$stationId/availability');

    if (response.data is! List) {
      throw const FormatException('Invalid availability response.');
    }

    return (response.data as List)
        .map(
          (item) =>
              AvailabilityWindow.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }
}
