import 'package:dio/dio.dart';

import 'models/booking_model.dart';

class BookingApi {
  BookingApi(this._dio);

  final Dio _dio;

  Future<BookingModel> createBooking({
    required int vehicleId,
    required String stationId,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final response = await _dio.post(
      '/api/bookings',
      data: {
        'vehicleId': vehicleId,
        'stationId': int.tryParse(stationId) ?? stationId,
        'startTime': startTime.toUtc().toIso8601String(),
        'endTime': endTime.toUtc().toIso8601String(),
      },
    );

    return BookingModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<List<BookingModel>> getMyBookings() async {
    final response = await _dio.get('/api/bookings');

    if (response.data is! List) {
      throw const FormatException('Invalid bookings response.');
    }

    return (response.data as List)
        .map(
          (item) => BookingModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<void> cancelBooking(int bookingId) async {
    await _dio.put('/api/bookings/$bookingId/cancel');
  }

  Future<List<ChargingSessionModel>> getMySessions() async {
    final response = await _dio.get('/api/users/me/sessions');

    if (response.data is! List) {
      throw const FormatException('Invalid sessions response.');
    }

    return (response.data as List)
        .map(
          (item) => ChargingSessionModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  Future<ChargingSessionModel> startSession(int bookingId) async {
    final response = await _dio.post('/api/bookings/$bookingId/sessions');
    return ChargingSessionModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<ChargingSessionModel> completeSession({
    required int sessionId,
    required double energyConsumedKwh,
  }) async {
    final response = await _dio.put(
      '/api/sessions/$sessionId/complete',
      data: {'energyConsumedKwh': energyConsumedKwh},
    );

    return ChargingSessionModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}
