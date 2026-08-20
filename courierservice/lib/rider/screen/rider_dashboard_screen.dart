
import 'package:courierservice/auth/auth_provider.dart';
import 'package:courierservice/entity/parcel_model.dart';
import 'package:courierservice/entity/rider_model.dart';
import 'package:courierservice/rider/provider/rider_provider.dart';
import 'package:courierservice/them/app_theme.dart';
import 'package:courierservice/util/api_constants.dart';
import 'package:courierservice/widget/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RiderDashboardScreen extends ConsumerWidget {
  const RiderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final riderAsync = ref.watch(currentRiderProvider);
    final summaryAsync = ref.watch(riderParcelSummaryProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rider Portal'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/login', (route) => false);
              }
            },
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(currentRiderProvider);
          ref.invalidate(riderParcelSummaryProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Profile card ──────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Builder(builder: (context) {
                      final rider = riderAsync.asData?.value;
                      final imageUrl =
                      rider != null && rider.image.isNotEmpty
                          ? '${ApiConstants.imgUrl}rider/${rider.image}'
                          : null;
                      return CircleAvatar(
                        radius: 32,
                        backgroundColor: AppTheme.danger.withValues(alpha: 0.1),
                        backgroundImage:
                        imageUrl != null ? NetworkImage(imageUrl) : null,
                        child: imageUrl == null
                            ? const Icon(Icons.person,
                            size: 30, color: AppTheme.danger)
                            : null,
                      );
                    }),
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
                          if ((user?.phone ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Row(
                                children: [
                                  Icon(Icons.phone,
                                      size: 13, color: Colors.grey.shade600),
                                  const SizedBox(width: 4),
                                  Text(user!.phone!,
                                      style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 13)),
                                ],
                              ),
                            ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            children: [
                              _Chip(label: user?.role ?? 'RIDER', color: AppTheme.danger),
                              Builder(builder: (context) {
                                final active =
                                    riderAsync.asData?.value?.active ?? false;
                                return _Chip(
                                  label: active ? 'Active' : 'Inactive',
                                  color: active
                                      ? AppTheme.success
                                      : AppTheme.secondary,
                                );
                              }),
                            ],
                          ),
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
                child: Text('Failed to load deliveries: $e'),
              ),
              data: (summary) => Column(
                children: [
                  // ── Stats ─────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Total Assigned',
                          value: summary.stats.total,
                          icon: Icons.inventory_2_outlined,
                          color: AppTheme.danger,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'In Transit',
                          value: summary.stats.inTransit,
                          icon: Icons.local_shipping_outlined,
                          color: AppTheme.primary,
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
                          color: AppTheme.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── My zones ──────────────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('MY COVERAGE ZONES',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            letterSpacing: 0.5)),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Builder(builder: (context) {
                        final zones =
                            riderAsync.asData?.value?.zones ?? const <ZoneSummary>[];
                        if (zones.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Center(
                              child: Text('No zones assigned yet.',
                                  style: TextStyle(color: Colors.grey.shade600)),
                            ),
                          );
                        }
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: zones
                              .map((z) => Chip(
                            avatar: const Icon(Icons.location_on,
                                size: 16, color: AppTheme.danger),
                            label: Text('${z.name} — ${z.districtName}'),
                          ))
                              .toList(),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Recent deliveries ─────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Recent Deliveries',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.danger),
                        onPressed: () =>
                            Navigator.of(context).pushNamed('/rider/deliveries'),
                        icon: const Icon(Icons.local_shipping, size: 18),
                        label: const Text('Manage'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (summary.recent.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text('No deliveries assigned yet.'),
                    )
                  else
                    ...summary.recent.map((p) => _RecentParcelTile(parcel: p)),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),

        ),

    );

  }


}


class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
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
                style:
                const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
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
        onTap: () => Navigator.of(context).pushNamed('/rider/deliveries'),
        leading: const Icon(Icons.inventory_2_outlined, color: AppTheme.danger),
        title: Text(parcel.trackingCode,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
            '${parcel.receiverName} • ${parcel.destinationPoliceStation}'),
        trailing: StatusBadge(status: parcel.status),
      ),
    );
  }
}

