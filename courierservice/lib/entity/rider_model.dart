/// Mirrors models/rider.model.ts (ZoneSummary + RiderResponseModel).

class ZoneSummary {
  ZoneSummary({
    required this.policeStationId,
    required this.name,
    required this.postalCode,
    required this.districtId,
    required this.districtName,
    required this.divisionId,
    required this.divisionName,
    required this.divisionNameBn,
    required this.countryId,
    required this.countryName,
  });

  final int policeStationId;
  final String name;
  final String postalCode;
  final int districtId;
  final String districtName;
  final int divisionId;
  final String divisionName;
  final String divisionNameBn;
  final int countryId;
  final String countryName;

  factory ZoneSummary.fromJson(Map<String, dynamic> json) => ZoneSummary(
    policeStationId: (json['policeStationId'] ?? 0) as int,
    name: (json['name'] ?? '') as String,
    postalCode: (json['postalCode'] ?? '') as String,
    districtId: (json['districtId'] ?? 0) as int,
    districtName: (json['districtName'] ?? '') as String,
    divisionId: (json['divisionId'] ?? 0) as int,
    divisionName: (json['divisionName'] ?? '') as String,
    divisionNameBn: (json['divisionNameBn'] ?? '') as String,
    countryId: (json['countryId'] ?? 0) as int,
    countryName: (json['countryName'] ?? '') as String,
  );
}

/// Mirrors RiderResponseDTO (backend) — used for API responses.
class RiderResponseModel {
  RiderResponseModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.vehicleType,
    required this.vehicleNumber,
    required this.nidNumber,
    this.rating,
    required this.totalDeliveries,
    required this.totalEarnings,
    required this.active,
    required this.image,
    required this.userId,
    required this.zones,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String vehicleType;
  final String vehicleNumber;
  final String nidNumber;
  final double? rating;
  final int totalDeliveries;
  final double totalEarnings;
  final bool active;
  final String image;
  final int userId;
  final List<ZoneSummary> zones;

  factory RiderResponseModel.fromJson(Map<String, dynamic> json) {
    num? asNum(dynamic v) =>
        v == null ? null : (v is num ? v : num.tryParse(v.toString()));

    return RiderResponseModel(
      id: (json['id'] ?? 0) as int,
      name: (json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      phone: (json['phone'] ?? '') as String,
      role: (json['role'] ?? '') as String,
      vehicleType: (json['vehicleType'] ?? '') as String,
      vehicleNumber: (json['vehicleNumber'] ?? '') as String,
      nidNumber: (json['nidNumber'] ?? '') as String,
      rating: asNum(json['rating'])?.toDouble(),
      totalDeliveries: (json['totalDeliveries'] ?? 0) as int,
      totalEarnings: (asNum(json['totalEarnings']) ?? 0).toDouble(),
      active: (json['active'] ?? false) as bool,
      image: (json['image'] ?? '') as String,
      userId: (json['userId'] ?? 0) as int,
      zones: (json['zones'] as List<dynamic>? ?? [])
          .map((e) => ZoneSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'role': role,
    'vehicleType': vehicleType,
    'vehicleNumber': vehicleNumber,
    'nidNumber': nidNumber,
    'rating': rating,
    'totalDeliveries': totalDeliveries,
    'totalEarnings': totalEarnings,
    'active': active,
    'image': image,
    'userId': userId,
  };
}
