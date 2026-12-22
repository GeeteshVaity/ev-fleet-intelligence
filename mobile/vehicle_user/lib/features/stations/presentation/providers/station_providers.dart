import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../shared/providers/app_providers.dart';
import '../../data/models/station_model.dart';
import '../../data/station_api.dart';

final stationApiProvider = Provider<StationApi>((ref) {
  return StationApi(ref.watch(dioClientProvider).dio);
});

class UserLocation {
  const UserLocation({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class UserLocationController extends AsyncNotifier<UserLocation?> {
  @override
  Future<UserLocation?> build() async => null;

  Future<void> fetchCurrentLocation() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_determineCurrentLocation);
  }

  Future<UserLocation> _determineCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception('Turn on location services and try again.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Location permission was denied.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission is disabled. Enable it in app settings.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );

    return UserLocation(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}

final userLocationProvider =
    AsyncNotifierProvider<UserLocationController, UserLocation?>(
      UserLocationController.new,
    );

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
  final location = ref.watch(userLocationProvider).asData?.value;
  if (location == null) return [];

  final radius = ref.watch(exploreRadiusProvider);

  return ref
      .watch(stationApiProvider)
      .getNearbyStations(
        latitude: location.latitude,
        longitude: location.longitude,
        radiusKm: radius,
      );
});

final stationDetailsProvider = FutureProvider.family<Station, String>((
  ref,
  stationId,
) {
  return ref.watch(stationApiProvider).getStation(stationId);
});

final stationAvailabilityProvider =
    FutureProvider.family<List<AvailabilityWindow>, String>((ref, stationId) {
      return ref.watch(stationApiProvider).getAvailability(stationId);
    });
