class VehicleModel {
  const VehicleModel({
    required this.id,
    required this.vehicleType,
    this.brand,
    required this.model,
    this.registrationNumber,
    this.batteryCapacityKwh,
    this.connectorType,
  });

  final int id;
  final String vehicleType;
  final String? brand;
  final String model;
  final String? registrationNumber;
  final double? batteryCapacityKwh;
  final String? connectorType;

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: (json['id'] as num).toInt(),
      vehicleType: json['vehicleType']?.toString() ?? '',
      brand: json['brand']?.toString(),
      model: json['model']?.toString() ?? '',
      registrationNumber: json['registrationNumber']?.toString(),
      batteryCapacityKwh: (json['batteryCapacityKwh'] as num?)?.toDouble(),
      connectorType: json['connectorType']?.toString(),
    );
  }

  String get title {
    final brandText = (brand ?? '').trim();
    return brandText.isEmpty ? model : '$brandText $model';
  }
}

Map<String, dynamic> vehicleBody({
  required String vehicleType,
  String? brand,
  required String model,
  String? registrationNumber,
  double? batteryCapacityKwh,
  String? connectorType,
}) {
  return {
    'vehicleType': vehicleType,
    'brand': (brand ?? '').trim().isEmpty ? null : brand!.trim(),
    'model': model,
    'registrationNumber':
        (registrationNumber ?? '').trim().isEmpty ? null : registrationNumber!.trim(),
    'batteryCapacityKwh': batteryCapacityKwh,
    'connectorType':
        (connectorType ?? '').trim().isEmpty ? null : connectorType!.trim(),
  };
}
