import 'package:courierservice/entity/parcel_model.dart';
import 'package:courierservice/widget/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../providers/customer_provider.dart';

/// Mirrors components/feature/customer/my-parcels-component/my-parcels-component.ts
class MyParcelsScreen extends ConsumerWidget {
  const MyParcelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parcelsAsync = ref.watch(myParcelsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Parcels')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(myParcelsProvider),
        child: parcelsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(
            children: [
              const SizedBox(height: 60),
              Center(child: Text('Failed to load parcels: $e')),
            ],
          ),
          data: (parcels) {
            if (parcels.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 80),
                  Icon(Icons.inventory_2_outlined,
                      size: 56, color: Colors.grey),
                  SizedBox(height: 12),
                  Center(child: Text('No parcels yet.')),
                ],
              );
            }
            final sorted = [...parcels]
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sorted.length,
              itemBuilder: (context, i) => _ParcelCard(parcel: sorted[i]),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed('/book-parcel'),
        icon: const Icon(Icons.add),
        label: const Text('Book Parcel'),
      ),
    );
  }
}

class _ParcelCard extends StatelessWidget {
  const _ParcelCard({required this.parcel});
  final ParcelResponse parcel;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context)
            .pushNamed('/track/${parcel.trackingCode}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    parcel.trackingCode,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  StatusBadge(status: parcel.status),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(child: Text('To: ${parcel.receiverName}')),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      parcel.destinationPoliceStation,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '৳${parcel.deliveryCharge.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    parcel.createdAt.split('T').first,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
