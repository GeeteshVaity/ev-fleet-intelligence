import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/app_providers.dart';
import '../../data/booking_api.dart';
import '../../data/models/booking_model.dart';

final bookingApiProvider = Provider<BookingApi>((ref) {
  return BookingApi(ref.watch(dioClientProvider).dio);
});

final myBookingsProvider = FutureProvider<List<BookingModel>>((ref) {
  return ref.watch(bookingApiProvider).getMyBookings();
});

final mySessionsProvider = FutureProvider<List<ChargingSessionModel>>((ref) {
  return ref.watch(bookingApiProvider).getMySessions();
});
