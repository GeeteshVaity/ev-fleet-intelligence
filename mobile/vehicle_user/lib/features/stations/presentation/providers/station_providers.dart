import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../shared/providers/app_providers.dart';
import '../../data/models/station_model.dart';
import '../../data/station_api.dart';

final stationApiProvider = Provider<StationApi>((ref) {
  return StationApi(ref.watch(dioClientProvider).dio);
});

class UserLocation {
  const UserLocation({
    required this.latitude,
    required this.longitude,
    this.isFallback = false,
  });

  final double latitude;
  final double longitude;
  final bool isFallback;
}

final userLocationProvider = FutureProvider<UserLocation>((ref) async {
  try {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (serviceEnabled) {
      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
          ),
        );

        return UserLocation(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      }
    }
  } catch (_) {
    // Fall back to the default location below.
  }

  return const UserLocation(
    latitude: 18.5204,
    longitude: 73.8567,
    isFallback: true,
  );
});

class ExploreRadius extends Notifier<double> {
  @override
  double build() => 10;

  void setRadius(double value) {
    state = value;
  }
}

final exploreRadiusProvider = NotifierProvider<ExploreRadius, double>(
  ExploreRadius.new,
);

final nearbyStationsProvider = FutureProvider<List<Station>>((ref) async {
  final location = await ref.watch(userLocationProvider.future);
  final radius = ref.watch(exploreRadiusProvider);

  return ref.watch(stationApiProvider).getNearbyStations(
        latitude: location.latitude,
        longitude: location.longitude,
        radiusKm: radius,
      );
});

final stationDetailsProvider =
    FutureProvider.family<Station, String>((ref, stationId) {
  return ref.watch(stationApiProvider).getStation(stationId);
});

final stationAvailabilityProvider =
    FutureProvider.family<List<AvailabilityWindow>, String>((ref, stationId) {
  return ref.watch(stationApiProvider).getAvailability(stationId);
});
