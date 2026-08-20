
import 'package:courierservice/entity/rider_model.dart';
import 'package:courierservice/util/api_client.dart';
import 'package:courierservice/util/api_constants.dart';
import 'package:dio/dio.dart';

class RiderRepository{

  RiderRepository(this._apiClient);

  final ApiClient _apiClient;
  Dio get _dio => _apiClient.dio;

  Future<RiderResponseModel> findByUserId(int userId) async {
    final res = await _dio.get(ApiConstants.riderByUserId(userId));
    return RiderResponseModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<RiderResponseModel> getById(int id) async {
    final res = await _dio.get(ApiConstants.riderById(id));
    return RiderResponseModel.fromJson(res.data as Map<String, dynamic>);
  }

  /// PATCH /api/rider/{id}/active?value=true
  Future<RiderResponseModel> setActive(int id, bool value) async {
    final res = await _dio.patch(
      '${ApiConstants.riderById(id)}/active',
      queryParameters: {'value': value},
    );
    return RiderResponseModel.fromJson(res.data as Map<String, dynamic>);
  }



}