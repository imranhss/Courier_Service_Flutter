import 'package:courierservice/entity/address_model.dart';
import 'package:courierservice/util/api_client.dart';
import 'package:courierservice/util/api_constants.dart';
import 'package:dio/dio.dart';

class AddressRepository {
  AddressRepository(this._apiClient);

  final ApiClient _apiClient;
  Dio get _dio => _apiClient.dio;

  Future<List<AddressItem>> getCountries() async {
    final res = await _dio.get(ApiConstants.country);
    return (res.data as List)
        .map((e) => AddressItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<AddressItem>> getDivisionsByCountry(int countryId) async {
    final res = await _dio.get(ApiConstants.divisionsByCountry(countryId));
    return (res.data as List)
        .map((e) => AddressItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<AddressItem>> getDistrictsByDivision(int divisionId) async {
    final res = await _dio.get(ApiConstants.districtsByDivision(divisionId));
    return (res.data as List)
        .map((e) => AddressItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<AddressItem>> getPoliceStationsByDistrict(int districtId) async {
    final res =
    await _dio.get(ApiConstants.policeStationsByDistrict(districtId));
    return (res.data as List)
        .map((e) => AddressItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}