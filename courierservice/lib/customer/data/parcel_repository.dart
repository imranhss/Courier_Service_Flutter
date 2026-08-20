import 'package:courierservice/entity/parcel_model.dart';
import 'package:courierservice/util/api_client.dart';
import 'package:courierservice/util/api_constants.dart';
import 'package:dio/dio.dart';


/// Mirrors services/parcel.service.ts (customer-facing subset: book, track,
/// cancel, calculate charge, getByCustomer).
class ParcelRepository {
  ParcelRepository(this._apiClient);

  final ApiClient _apiClient;
  Dio get _dio => _apiClient.dio;

  Future<ParcelResponse> book(ParcelBookRequest dto) async {
    final res = await _dio.post(ApiConstants.bookParcel, data: dto.toJson());
    return ParcelResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<ParcelResponse>> getByCustomer(int customerId) async {
    final res = await _dio.get(ApiConstants.parcelsByCustomer(customerId));
    if (res.statusCode == 204 || res.data == null) return [];
    return (res.data as List)
        .map((e) => ParcelResponse.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ParcelResponse> track(String trackingCode) async {
    final res = await _dio.get(ApiConstants.trackParcel(trackingCode));
    return ParcelResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<ParcelResponse> cancel(int id, int customerId) async {
    final res = await _dio.patch(
      ApiConstants.cancelParcel(id),
      queryParameters: {'customerId': customerId},
    );
    return ParcelResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<double> calculateCharge({
    required double weight,
    required String serviceType,
    double codAmount = 0,
  }) async {
    final res = await _dio.get(
      ApiConstants.calculateCharge,
      queryParameters: {
        'weight': weight,
        'serviceType': serviceType,
        'codAmount': codAmount,
      },
    );
    final data = res.data;
    return (data is num) ? data.toDouble() : double.parse(data.toString());
  }

  /// Client-side aggregation for the dashboard — mirrors
  /// `getSummaryForCustomer()` in parcel.service.ts, which also just
  /// derives stats from the full list rather than a dedicated endpoint.
  Future<({ParcelStats stats, List<ParcelResponse> recent})>
      getSummaryForCustomer(int customerId) async {
    final parcels = await getByCustomer(customerId);

    final stats = ParcelStats(
      total: parcels.length,
      pending:
          parcels.where((p) => p.status == ParcelStatus.pending).length,
      inTransit: parcels
          .where((p) =>
              p.status == ParcelStatus.inTransit ||
              p.status == ParcelStatus.atHub ||
              p.status == ParcelStatus.outForDelivery)
          .length,
      delivered:
          parcels.where((p) => p.status == ParcelStatus.delivered).length,
    );

    final sorted = [...parcels]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return (stats: stats, recent: sorted.take(5).toList());
  }


  // ── Rider ──────────────────────────────────────────────

  /// GET /api/parcels/rider/{riderId}
  Future<List<ParcelResponse>> getByRider(int riderId) async {
    final res = await _dio.get(ApiConstants.parcelsByRider(riderId));
    if (res.statusCode == 204 || res.data == null) return [];
    return (res.data as List)
        .map((e) => ParcelResponse.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Rider marks an assigned parcel as picked up from the sender.
  /// PATCH /api/parcels/{id}/pickup?riderId=..&note=..&location=..
  Future<ParcelResponse> pickup(
      int id,
      int riderId, {
        String? note,
        String? location,
      }) async {
    final res = await _dio.patch(
      ApiConstants.pickupParcel(id),
      queryParameters: {
        'riderId': riderId,
        if (note != null && note.isNotEmpty) 'note': note,
        if (location != null && location.isNotEmpty) 'location': location,
      },
    );
    return ParcelResponse.fromJson(res.data as Map<String, dynamic>);
  }

  /// Rider progresses a parcel's status (in transit / out for delivery /
  /// delivered / returned). PATCH /api/parcels/{id}/status
  Future<ParcelResponse> updateStatus(int id, StatusUpdateRequest dto) async {
    final res = await _dio.patch(
      ApiConstants.updateParcelStatus(id),
      data: dto.toJson(),
    );
    return ParcelResponse.fromJson(res.data as Map<String, dynamic>);
  }

  /// Mirrors Riderdashboard.loadParcels() stats computation.
  Future<({ParcelStats stats, List<ParcelResponse> recent})>
  getSummaryForRider(int riderId) async {
    final parcels = await getByRider(riderId);

    final stats = ParcelStats(
      total: parcels.length,
      delivered:
      parcels.where((p) => p.status == ParcelStatus.delivered).length,
      inTransit: parcels
          .where((p) =>
      p.status == ParcelStatus.inTransit ||
          p.status == ParcelStatus.pickedUp)
          .length,
      pending: parcels.where((p) => p.status == ParcelStatus.pending).length,
    );

    final sorted = [...parcels]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return (stats: stats, recent: sorted.take(6).toList());
  }





}
