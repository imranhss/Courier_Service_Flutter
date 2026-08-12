/// Mirrors models/customer.model.ts (CustomerModel + CustomerResponseModel).

class CustomerModel {
  CustomerModel({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.address,
    this.fullAddress,
    required this.gender,
    required this.dob,
    required this.policeStationId,
  });

  final int? id;
  final String name;
  final String email;
  final String phone;
  final String password;
  final String address;
  final String? fullAddress;
  final String gender;
  final String dob; // yyyy-MM-dd
  final int policeStationId;

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'password': password,
    'address': address,
    'gender': gender,
    'dob': dob,
    'policeStationId': policeStationId,
  };

  CustomerModel copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? password,
    String? address,
    String? gender,
    String? dob,
    int? policeStationId,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      address: address ?? this.address,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      policeStationId: policeStationId ?? this.policeStationId,
    );
  }
}

class CustomerResponseModel {
  CustomerResponseModel({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    this.fullAddress,
    required this.gender,
    required this.dob,
    required this.image,
    required this.policeStationId,
    this.countryName,
    this.policeStationName,
    this.districtName,
    this.divisionName,
  });

  final int? id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String? fullAddress;
  final String gender;
  final String dob;
  final String image;
  final int policeStationId;
  final String? countryName;
  final String? policeStationName;
  final String? districtName;
  final String? divisionName;

  factory CustomerResponseModel.fromJson(Map<String, dynamic> json) =>
      CustomerResponseModel(
        id: json['id'] as int?,
        name: (json['name'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        phone: (json['phone'] ?? '') as String,
        address: (json['address'] ?? '') as String,
        fullAddress: json['fullAddress'] as String?,
        gender: (json['gender'] ?? '') as String,
        dob: (json['dob'] ?? '') as String,
        image: (json['image'] ?? '') as String,
        policeStationId: (json['policeStationId'] ?? 0) as int,
        countryName: json['countryName'] as String?,
        policeStationName: json['policeStationName'] as String?,
        districtName: json['districtName'] as String?,
        divisionName: json['divisionName'] as String?,
      );
}
