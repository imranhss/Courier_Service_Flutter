import 'package:courierservice/auth/auth_provider.dart';
import 'package:courierservice/auth/providers.dart';
import 'package:courierservice/entity/customer_model.dart';
import 'package:courierservice/entity/parcel_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../data/customer_repository.dart';
import '../data/parcel_repository.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(ref.watch(apiClientProvider));
});

final parcelRepositoryProvider = Provider<ParcelRepository>((ref) {
  return ParcelRepository(ref.watch(apiClientProvider));
});

/// The logged-in customer's profile — keyed off the authenticated user's
/// `userId`, mirroring `customerService.findByUserId(this.userId)` in
/// customerdashboard.ts / customer-profile-component.ts.
final currentCustomerProvider =
    FutureProvider.autoDispose<CustomerResponseModel?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(customerRepositoryProvider).findByUserId(user.userId!);
});

/// Dashboard summary (stats + recent parcels) for the current customer.
final customerParcelSummaryProvider =
    FutureProvider.autoDispose<({ParcelStats stats, List<ParcelResponse> recent})>(
        (ref) async {
  final customer = await ref.watch(currentCustomerProvider.future);
  if (customer?.id == null) {
    return (stats: ParcelStats(), recent: const <ParcelResponse>[]);
  }
  return ref
      .watch(parcelRepositoryProvider)
      .getSummaryForCustomer(customer!.id!);
});

/// Full parcel list for "My Parcels" screen.
final myParcelsProvider =
    FutureProvider.autoDispose<List<ParcelResponse>>((ref) async {
  final customer = await ref.watch(currentCustomerProvider.future);
  if (customer?.id == null) return <ParcelResponse>[];
  return ref.watch(parcelRepositoryProvider).getByCustomer(customer!.id!);
});
