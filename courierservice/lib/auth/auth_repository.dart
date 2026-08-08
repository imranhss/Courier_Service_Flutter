

import 'package:courierservice/entity/request/ForgotPasswordRequest.dart';
import 'package:courierservice/entity/request/LoginRequest.dart';
import 'package:courierservice/entity/request/ResetPasswordRequest.dart';
import 'package:courierservice/entity/response/LoginResponse.dart';
import 'package:courierservice/service/storage_service.dart';
import 'package:courierservice/util/api_client.dart';
import 'package:courierservice/util/api_constants.dart';
import 'package:dio/dio.dart';

class AuthRepository{

  AuthRepository(this._apiClient, this._storageService);

  final ApiClient _apiClient;
  final StorageService _storageService;

  Dio get _dio => _apiClient.dio;

  Future<LoginResponse> login(LoginRequest dto) async {
    final res = await _dio.post(ApiConstants.login, data: dto.toJson());
    final loginRes = LoginResponse.fromJson(res.data as Map<String, dynamic>);
    await _storageService.saveSession(loginRes);
    return loginRes;
  }

  Future<void> logout() => _storageService.clearSession();


  Future<String> forgotPassword(ForgotPasswordRequest dto) async {
    final res = await _dio.post(
      ApiConstants.forgotPassword,
      data: dto.toJson(),
      options: Options(responseType: ResponseType.plain),
    );
    return res.data.toString();
  }

  Future<String> resetPassword(ResetPasswordRequest dto) async {
    final res = await _dio.post(
      ApiConstants.resetPassword,
      data: dto.toJson(),
      options: Options(responseType: ResponseType.plain),
    );
    return res.data.toString();
  }

  Future<String> verifyEmail(String token) async {
    final res = await _dio.get(
      ApiConstants.verifyEmail,
      queryParameters: {'token': token},
      options: Options(responseType: ResponseType.plain),
    );
    return res.data.toString();
  }


}