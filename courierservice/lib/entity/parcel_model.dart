/// Mirrors models/parcel.model.ts + models/agentParcelrequest.model.ts

// ── Enums (kept as plain strings to match backend JSON exactly) ──────────
class ParcelType {
  static const document = 'DOCUMENT';
  static const product = 'PRODUCT';
  static const fragile = 'FRAGILE';
  static const heavy = 'HEAVY';
  static const perishable = 'PERISHABLE';
  static const values = [document, product, fragile, heavy, perishable];
}

class ServiceType {
  static const standard = 'STANDARD';
  static const express = 'EXPRESS';
  static const sameDay = 'SAME_DAY';
  static const overnight = 'OVERNIGHT';
  static const values = [standard, express, sameDay, overnight];
}

class Priority {
  static const low = 'LOW';
  static const normal = 'NORMAL';
  static const high = 'HIGH';
  static const urgent = 'URGENT';
  static const values = [low, normal, high, urgent];
}

class PaymentMethod {
  static const cash = 'CASH';
  static const bkash = 'BKASH';
  static const cod = 'COD';
  static const nagad = 'NAGAD';
  static const sslcommerz = 'SSLCOMMERZ';
  static const prepaid = 'PREPAID';
  static const values = [cash, cod, bkash, nagad, sslcommerz, prepaid];
}



class ParcelStatus {
  static const pending = 'PENDING';
  static const assigned = 'ASSIGNED';
  static const pickedUp = 'PICKED_UP';
  static const inTransit = 'IN_TRANSIT';
  static const outForDelivery = 'OUT_FOR_DELIVERY';
  static const delivered = 'DELIVERED';
  static const cancelled = 'CANCELLED';
  static const returned = 'RETURNED';
  static const atHub = 'AT_HUB';
}

/// UI badge/label metadata — mirrors PARCEL_STATUS_META.
class ParcelStatusMeta {
  static const Map<String, String> label = {
    ParcelStatus.pending: 'Pending',
    ParcelStatus.pickedUp: 'Picked Up',
    ParcelStatus.inTransit: 'In Transit',
    ParcelStatus.outForDelivery: 'Out for Delivery',
    ParcelStatus.delivered: 'Delivered',
    ParcelStatus.returned: 'Returned',
    ParcelStatus.cancelled: 'Cancelled',
    ParcelStatus.atHub: 'At Hub',
  };

  static String labelFor(String status) => label[status] ?? status;
}

// ── History entry ──────────────────────────────────────────────────────
class HistoryEntry {
  HistoryEntry({
    required this.id,
    required this.status,
    required this.note,
    required this.location,
    required this.timestamp,
    required this.performedBy,
    required this.riderId,
  });

  final int id;
  final String status;
  final String note;
  final String location;
  final String timestamp;
  final String performedBy;
  final int? riderId;

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
    id: (json['id'] ?? 0) as int,
    status: (json['status'] ?? '') as String,
    note: (json['note'] ?? '') as String,
    location: (json['location'] ?? '') as String,
    timestamp: (json['timestamp'] ?? '') as String,
    performedBy: (json['performedBy'] ?? '') as String,
    riderId: json['riderId'] as int?,
  );
}

// ── Full parcel response (mirrors ParcelResponseDTO) ─────────────────────
class ParcelResponse {
  ParcelResponse({
    required this.id,
    required this.trackingCode,
    required this.senderName,
    required this.senderPhone,
    required this.senderAddress,
    required this.originPoliceStation,
    required this.originDistrict,
    required this.originDivision,
    required this.receiverName,
    required this.receiverPhone,
    required this.receiverAddress,
    required this.destinationPoliceStation,
    required this.destinationDistrict,
    required this.destinationDivision,
    required this.parcelType,
    required this.weight,
    required this.description,
    required this.specialInstructions,
    required this.serviceType,
    required this.priority,
    required this.deliveryCharge,
    this.codAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.status,
    required this.estimatedDelivery,
    required this.createdAt,
    required this.updatedAt,
    this.customerId,
    this.customerName,
    this.customerPhone,
    this.riderId,
    this.riderName,
    this.riderPhone,
    this.agentId,
    this.agentName,
    this.agentHubName,
    required this.history,
  });

  final int id;
  final String trackingCode;

  final String senderName;
  final String senderPhone;
  final String senderAddress;
  final String originPoliceStation;
  final String originDistrict;
  final String originDivision;

  final String receiverName;
  final String receiverPhone;
  final String receiverAddress;
  final String destinationPoliceStation;
  final String destinationDistrict;
  final String destinationDivision;

  final String parcelType;
  final double weight;
  final String description;
  final String specialInstructions;

  final String serviceType;
  final String priority;
  final double deliveryCharge;
  final double? codAmount;

  final String paymentMethod;
  final String paymentStatus;

  final String status;
  final String? estimatedDelivery;
  final String createdAt;
  final String updatedAt;

  final int? customerId;
  final String? customerName;
  final String? customerPhone;

  final int? riderId;
  final String? riderName;
  final String? riderPhone;

  final int? agentId;
  final String? agentName;
  final String? agentHubName;

  final List<HistoryEntry> history;

  factory ParcelResponse.fromJson(Map<String, dynamic> json) {
    num? asNum(dynamic v) => v == null ? null : (v is num ? v : num.tryParse(v.toString()));

    return ParcelResponse(
      id: (json['id'] ?? 0) as int,
      trackingCode: (json['trackingCode'] ?? '') as String,
      senderName: (json['senderName'] ?? '') as String,
      senderPhone: (json['senderPhone'] ?? '') as String,
      senderAddress: (json['senderAddress'] ?? '') as String,
      originPoliceStation: (json['originPoliceStation'] ?? '') as String,
      originDistrict: (json['originDistrict'] ?? '') as String,
      originDivision: (json['originDivision'] ?? '') as String,
      receiverName: (json['receiverName'] ?? '') as String,
      receiverPhone: (json['receiverPhone'] ?? '') as String,
      receiverAddress: (json['receiverAddress'] ?? '') as String,
      destinationPoliceStation:
      (json['destinationPoliceStation'] ?? '') as String,
      destinationDistrict: (json['destinationDistrict'] ?? '') as String,
      destinationDivision: (json['destinationDivision'] ?? '') as String,
      parcelType: (json['parcelType'] ?? '') as String,
      weight: (asNum(json['weight']) ?? 0).toDouble(),
      description: (json['description'] ?? '') as String,
      specialInstructions: (json['specialInstructions'] ?? '') as String,
      serviceType: (json['serviceType'] ?? '') as String,
      priority: (json['priority'] ?? '') as String,
      deliveryCharge: (asNum(json['deliveryCharge']) ?? 0).toDouble(),
      codAmount: asNum(json['codAmount'])?.toDouble(),
      paymentMethod: (json['paymentMethod'] ?? '') as String,
      paymentStatus: (json['paymentStatus'] ?? '') as String,
      status: (json['status'] ?? '') as String,
      estimatedDelivery: json['estimatedDelivery'] as String?,
      createdAt: (json['createdAt'] ?? '') as String,
      updatedAt: (json['updatedAt'] ?? '') as String,
      customerId: json['customerId'] as int?,
      customerName: json['customerName'] as String?,
      customerPhone: json['customerPhone'] as String?,
      riderId: json['riderId'] as int?,
      riderName: json['riderName'] as String?,
      riderPhone: json['riderPhone'] as String?,
      agentId: json['agentId'] as int?,
      agentName: json['agentName'] as String?,
      agentHubName: json['agentHubName'] as String?,
      history: (json['history'] as List<dynamic>? ?? [])
          .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ParcelStats {
  ParcelStats({
    this.total = 0,
    this.inTransit = 0,
    this.delivered = 0,
    this.pending = 0,
  });

  final int total;
  final int inTransit;
  final int delivered;
  final int pending;
}

/// Mirrors AgentParcelRequest — reused by customers booking their own parcel
/// (customerId set, agentId omitted / 0).
class ParcelBookRequest {
  ParcelBookRequest({
    this.agentId,
    this.customerId,
    required this.senderName,
    required this.senderPhone,
    required this.senderAddress,
    this.originPoliceStationId,
    required this.receiverName,
    required this.receiverPhone,
    required this.receiverAddress,
    required this.destinationPoliceStationId,
    required this.parcelType,
    required this.weight,
    required this.description,
    required this.specialInstructions,
    required this.serviceType,
    required this.priority,
    required this.paymentMethod,
    required this.codAmount,
  });

  final int? agentId;
  final int? customerId;

  final String senderName;
  final String senderPhone;
  final String senderAddress;
  final int? originPoliceStationId;

  final String receiverName;
  final String receiverPhone;
  final String receiverAddress;
  final int destinationPoliceStationId;

  final String parcelType;
  final double weight;
  final String description;
  final String specialInstructions;

  final String serviceType;
  final String priority;

  final String paymentMethod;
  final double codAmount;

  Map<String, dynamic> toJson() => {
    if (agentId != null) 'agentId': agentId,
    if (customerId != null) 'customerId': customerId,
    'senderName': senderName,
    'senderPhone': senderPhone,
    'senderAddress': senderAddress,
    if (originPoliceStationId != null)
      'originPoliceStationId': originPoliceStationId,
    'receiverName': receiverName,
    'receiverPhone': receiverPhone,
    'receiverAddress': receiverAddress,
    'destinationPoliceStationId': destinationPoliceStationId,
    'parcelType': parcelType,
    'weight': weight,
    'description': description,
    'specialInstructions': specialInstructions,
    'serviceType': serviceType,
    'priority': priority,
    'paymentMethod': paymentMethod,
    'codAmount': codAmount,
  };
}

/// Mirrors StatusUpdateRequest (Angular) / StatusUpdateRequestDTO (backend).
class StatusUpdateRequest {
  StatusUpdateRequest({
    required this.status,
    this.note,
    this.location,
    this.riderId,
    this.nextHubPoliceStationId,
  });

  final String status;
  final String? note;
  final String? location;
  final int? riderId;
  final int? nextHubPoliceStationId;

  Map<String, dynamic> toJson() => {
    'status': status,
    if (note != null && note!.isNotEmpty) 'note': note,
    if (location != null && location!.isNotEmpty) 'location': location,
    if (riderId != null) 'riderId': riderId,
    if (nextHubPoliceStationId != null)
      'nextHubPoliceStationId': nextHubPoliceStationId,
  };
}


