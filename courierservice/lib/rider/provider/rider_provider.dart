

import 'package:courierservice/auth/auth_provider.dart';
import 'package:courierservice/auth/providers.dart';
import 'package:courierservice/customer/providers/customer_provider.dart';
import 'package:courierservice/entity/parcel_model.dart';
import 'package:courierservice/entity/rider_model.dart';
import 'package:courierservice/rider/data/rider_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final riderRepositoryProvider = Provider<RiderRepository>((ref) {
  return RiderRepository(ref.watch(apiClientProvider));
});


/// The rider profile for the currently logged-in user.
/// Mirrors Riderdashboard.loadRider() / RiderDeliveries.loadRiderThenParcels().
final currentRiderProvider =
FutureProvider.autoDispose<RiderResponseModel?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null || user.userId == null) return null;
  return ref.watch(riderRepositoryProvider).findByUserId(user.userId!);
});

/// Dashboard summary (stats + recent parcels) for the current rider.
final riderParcelSummaryProvider = FutureProvider.autoDispose<
    ({ParcelStats stats, List<ParcelResponse> recent})>((ref) async {
  final rider = await ref.watch(currentRiderProvider.future);
  if (rider == null) {
    return (stats: ParcelStats(), recent: const <ParcelResponse>[]);
  }
  return ref.watch(parcelRepositoryProvider).getSummaryForRider(rider.id);
});

/// Full delivery list for "My Deliveries" screen.
final riderDeliveriesProvider =
FutureProvider.autoDispose<List<ParcelResponse>>((ref) async {
  final rider = await ref.watch(currentRiderProvider.future);
  if (rider == null) return <ParcelResponse>[];
  final parcels =
  await ref.watch(parcelRepositoryProvider).getByRider(rider.id);
  return [...parcels]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
});