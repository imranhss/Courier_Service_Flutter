import 'dart:io';

import 'package:flutter/foundation.dart';

class ApiConstants {

  ApiConstants._();

  static String get host {
    if (kIsWeb) {
      // Flutter Web
      return 'localhost';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      // Android Emulator
        return '10.0.2.2';

      case TargetPlatform.iOS:
      // iOS Simulator
        return 'localhost';

      default:
      // Windows / macOS / Linux
        return 'localhost';
    }
  }

  static String get baseUrl => 'http://$host:8085/api/';
  static String get imgUrl => 'http://$host:8085/images/';
  // ── Auth ───────────────────────────────────────────────
  static const String login = 'auth/login';
  static const String forgotPassword = 'auth/forgot-password';
  static const String resetPassword = 'auth/reset-password';
  static const String verifyEmail = 'auth/verify-email';

  // ── Customer ───────────────────────────────────────────
  static const String customer = 'customer/';
  static String customerByUserId(int userId) => 'customer/user/$userId';
  static String customerById(int id) => 'customer/$id';

  // ── Address hierarchy ────────────────────────────────────
  static const String country = 'country/';
  static String divisionsByCountry(int countryId) =>
      'division/country/$countryId';
  static String districtsByDivision(int divisionId) => 'district/$divisionId';
  static String policeStationsByDistrict(int districtId) =>
      'policeStation/district/$districtId';
  static String policeStationSearch(String keyword) =>
      'policeStation/search?keyword=$keyword';

  // ── Parcels ────────────────────────────────────────────
  static const String parcels = 'parcels';
  static const String bookParcel = 'parcels/book';
  static String parcelsByCustomer(int customerId) =>
      'parcels/customer/$customerId';
  static String trackParcel(String trackingCode) =>
      'parcels/track/$trackingCode';
  static String cancelParcel(int id) => 'parcels/$id/cancel';
  static const String calculateCharge = 'parcels/calculate';

  // ── Rider ────────────────────────────────────────────
  static const String rider = 'rider/';
  static String riderByUserId(int userId) => 'rider/user/$userId';
  static String riderById(int id) => 'rider/$id';

  // ── Parcels (rider actions) ─────────────────────────────
  static String parcelsByRider(int riderId) => 'parcels/rider/$riderId';
  static String pickupParcel(int id) => 'parcels/$id/pickup';
  static String updateParcelStatus(int id) => 'parcels/$id/status';


}