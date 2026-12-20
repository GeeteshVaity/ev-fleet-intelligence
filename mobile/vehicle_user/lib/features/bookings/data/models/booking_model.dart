class BookingModel {
  const BookingModel({
    required this.id,
    this.seekerUserId,
    this.vehicleId,
    this.stationId,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.estimatedCost,
    this.createdAt,
  });

  final int id;
  final int? seekerUserId;
  final int? vehicleId;
  final int? stationId;
  final DateTime startTime;
  final DateTime endTime;
  final String status;
  final double? estimatedCost;
  final DateTime? createdAt;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: (json['id'] as num).toInt(),
      seekerUserId: (json['seekerUserId'] as num?)?.toInt(),
      vehicleId: (json['vehicleId'] as num?)?.toInt(),
      stationId: (json['stationId'] as num?)?.toInt(),
      startTime:
          DateTime.tryParse(json['startTime']?.toString() ?? '')?.toLocal() ??
              DateTime.now(),
      endTime:
          DateTime.tryParse(json['endTime']?.toString() ?? '')?.toLocal() ??
              DateTime.now(),
      status: json['status']?.toString() ?? 'PENDING',
      estimatedCost: (json['estimatedCost'] as num?)?.toDouble(),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'].toString())?.toLocal(),
    );
  }
}

class ChargingSessionModel {
  const ChargingSessionModel({
    required this.id,
    required this.bookingId,
    this.actualStartTime,
    this.actualEndTime,
    this.energyConsumedKwh,
    this.finalCost,
    required this.status,
  });

  final int id;
  final int? bookingId;
  final DateTime? actualStartTime;
  final DateTime? actualEndTime;
  final double? energyConsumedKwh;
  final double? finalCost;
  final String status;

  factory ChargingSessionModel.fromJson(Map<String, dynamic> json) {
    return ChargingSessionModel(
      id: (json['id'] as num).toInt(),
      bookingId: (json['bookingId'] as num?)?.toInt(),
      actualStartTime: json['actualStartTime'] == null
          ? null
          : DateTime.tryParse(json['actualStartTime'].toString())?.toLocal(),
      actualEndTime: json['actualEndTime'] == null
          ? null
          : DateTime.tryParse(json['actualEndTime'].toString())?.toLocal(),
      energyConsumedKwh: (json['energyConsumedKwh'] as num?)?.toDouble(),
      finalCost: (json['finalCost'] as num?)?.toDouble(),
      status: json['status']?.toString() ?? 'IN_PROGRESS',
    );
  }
}
