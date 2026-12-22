class Station {
  const Station({
    required this.id,
    required this.stationName,
    this.ownerUserId,
    this.providerType,
    this.accessType,
    this.address,
    this.latitude,
    this.longitude,
    this.connectorType,
    this.powerKw,
    this.pricePerKwh,
    this.active = true,
    this.createdAt,
  });

  final String id;
  final String stationName;
  final String? ownerUserId;
  final String? providerType;
  final String? accessType;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? connectorType;
  final double? powerKw;
  final double? pricePerKwh;
  final bool active;
  final DateTime? createdAt;

  factory Station.fromJson(Map<String, dynamic> json) {
    return Station(
      id: json['id']?.toString() ?? '',
      stationName: json['stationName']?.toString() ?? '',
      ownerUserId: json['ownerUserId']?.toString(),
      providerType: json['providerType']?.toString(),
      accessType: json['accessType']?.toString(),
      address: json['address']?.toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      connectorType: json['connectorType']?.toString(),
      powerKw: (json['powerKw'] as num?)?.toDouble(),
      pricePerKwh: (json['pricePerKwh'] as num?)?.toDouble(),
      active: json['active'] as bool? ?? true,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'].toString()),
    );
  }
}

class AvailabilityWindow {
  const AvailabilityWindow({
    required this.id,
    required this.stationId,
    required this.startTime,
    required this.endTime,
    required this.status,
  });

  final String id;
  final String stationId;
  final DateTime startTime;
  final DateTime endTime;
  final String status;

  bool containsBooking(DateTime start, DateTime end) {
    return status.toUpperCase() == 'AVAILABLE' &&
        !start.isBefore(startTime) &&
        !end.isAfter(endTime) &&
        end.isAfter(start);
  }

  factory AvailabilityWindow.fromJson(Map<String, dynamic> json) {
    return AvailabilityWindow(
      id: json['id']?.toString() ?? '',
      stationId: json['stationId']?.toString() ?? '',
      startTime:
          DateTime.tryParse(json['startTime']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
      endTime:
          DateTime.tryParse(json['endTime']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
      status: json['status']?.toString() ?? 'AVAILABLE',
    );
  }
}
