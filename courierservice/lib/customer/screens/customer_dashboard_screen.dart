import 'package:courierservice/auth/auth_provider.dart';
import 'package:courierservice/entity/customer_model.dart';
import 'package:courierservice/entity/parcel_model.dart';
import 'package:courierservice/them/app_theme.dart';
import 'package:courierservice/util/api_constants.dart';
import 'package:courierservice/widget/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/customer_provider.dart';

/// Mirrors components/feature/customer/customerdashboard/customerdashboard.ts
class CustomerDashboardScreen extends ConsumerWidget {
  const CustomerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final customerAsync = ref.watch(currentCustomerProvider);
    final summaryAsync = ref.watch(customerParcelSummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login', (route) => false);
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(currentCustomerProvider);
          ref.invalidate(customerParcelSummaryProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Builder(
                      builder: (context) {
                        final customer = customerAsync.asData?.value;

                        final imageUrl =
                        customer != null && customer.image.isNotEmpty
                            ? '${ApiConstants.imgUrl}customer/${customer.image}'
                            : null;

                        return CircleAvatar(
                          radius: 28,
                          backgroundColor: AppTheme.primary.withOpacity(0.1),
                          backgroundImage:
                          imageUrl != null ? NetworkImage(imageUrl) : null,
                          child: imageUrl == null
                              ? Text(
                            (user?.name?.isNotEmpty ?? false)
                                ? user!.name![0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary,
                            ),
                          )
                              : null,
                        );
                      },
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.name ?? '',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 2),
                          Text(user?.email ?? '',
                              style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            summaryAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text('Failed to load parcels: $e'),
              ),
              data: (summary) => Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Total',
                          value: summary.stats.total,
                          icon: Icons.inventory_2_outlined,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'In Transit',
                          value: summary.stats.inTransit,
                          icon: Icons.local_shipping_outlined,
                          color: AppTheme.info,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Delivered',
                          value: summary.stats.delivered,
                          icon: Icons.check_circle_outline,
                          color: AppTheme.success,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'Pending',
                          value: summary.stats.pending,
                          icon: Icons.hourglass_empty,
                          color: AppTheme.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Recent Parcels',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      TextButton(
                        onPressed: () =>
                            Navigator.of(context).pushNamed('/my-parcels'),
                        child: const Text('View all'),
                      ),
                    ],
                  ),
                  if (summary.recent.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text('No parcels yet.'),
                    )
                  else
                    ...summary.recent.map((p) => _RecentParcelTile(parcel: p)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _ActionsRow(),
          ],
        ),
      ),
    );
  }
}



class _ActionsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () => Navigator.of(context).pushNamed('/book-parcel'),
            icon: const Icon(Icons.add_box_outlined),
            label: const Text('Book Parcel'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pushNamed('/profile'),
            icon: const Icon(Icons.person_outline),
            label: const Text('Profile'),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text('$value',
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

class _RecentParcelTile extends StatelessWidget {
  const _RecentParcelTile({required this.parcel});
  final ParcelResponse parcel;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => Navigator.of(context)
            .pushNamed('/track/${parcel.trackingCode}'),
        leading: const Icon(Icons.inventory_2_outlined),
        title: Text(parcel.trackingCode,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('To: ${parcel.receiverName}'),
        trailing: StatusBadge(status: parcel.status),
      ),
    );
  }
}
