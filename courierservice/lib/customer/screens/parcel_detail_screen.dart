import 'package:courierservice/entity/parcel_model.dart';
import 'package:courierservice/them/app_theme.dart';
import 'package:courierservice/util/api_client.dart';
import 'package:courierservice/widget/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../providers/customer_provider.dart';

/// Mirrors the tracking view used by both `track-on-behalf` and
/// `my-parcels` "view details" (ParcelService.track / .cancel).
class ParcelDetailScreen extends ConsumerStatefulWidget {
  const ParcelDetailScreen({super.key, required this.trackingCode});

  final String trackingCode;

  @override
  ConsumerState<ParcelDetailScreen> createState() =>
      _ParcelDetailScreenState();
}

class _ParcelDetailScreenState extends ConsumerState<ParcelDetailScreen> {
  ParcelResponse? _parcel;
  bool _loading = true;
  bool _cancelling = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ref
          .read(parcelRepositoryProvider)
          .track(widget.trackingCode);
      setState(() => _parcel = res);
    } catch (e) {
      setState(() => _error = apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _cancel() async {
    final customer = await ref.read(currentCustomerProvider.future);
    if (_parcel == null || customer?.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Parcel'),
        content: const Text('Are you sure you want to cancel this parcel?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('No')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Yes, cancel')),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _cancelling = true);
    try {
      final res = await ref
          .read(parcelRepositoryProvider)
          .cancel(_parcel!.id, customer!.id!);
      setState(() => _parcel = res);
      ref.invalidate(myParcelsProvider);
      ref.invalidate(customerParcelSummaryProvider);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Parcel cancelled.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.trackingCode)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: ErrorBanner(message: _error!),
                )
              : _parcel == null
                  ? const SizedBox.shrink()
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              StatusBadge(status: _parcel!.status),
                              Text(
                                '৳${_parcel!.deliveryCharge.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          _InfoCard(
                            title: 'Sender',
                            icon: Icons.person_pin_circle_outlined,
                            lines: [
                              _parcel!.senderName,
                              _parcel!.senderPhone,
                              _parcel!.senderAddress,
                            ],
                          ),
                          const SizedBox(height: 12),
                          _InfoCard(
                            title: 'Receiver',
                            icon: Icons.local_shipping_outlined,
                            lines: [
                              _parcel!.receiverName,
                              _parcel!.receiverPhone,
                              _parcel!.receiverAddress,
                            ],
                          ),
                          const SizedBox(height: 12),
                          _InfoCard(
                            title: 'Parcel',
                            icon: Icons.inventory_2_outlined,
                            lines: [
                              'Type: ${_parcel!.parcelType}',
                              'Weight: ${_parcel!.weight} kg',
                              'Service: ${_parcel!.serviceType}',
                              'Priority: ${_parcel!.priority}',
                              'Payment: ${_parcel!.paymentMethod} (${_parcel!.paymentStatus})',
                              if (_parcel!.codAmount != null)
                                'COD: ৳${_parcel!.codAmount!.toStringAsFixed(2)}',
                            ],
                          ),

                          const SizedBox(height: 20),
                          const Text('Tracking History',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 12),
                          if (_parcel!.history.isEmpty)
                            const Text('No tracking history yet.')
                          else
                            ..._parcel!.history.reversed.map(
                              (h) => _TimelineTile(entry: h),
                            ),

                          if (_parcel!.status == ParcelStatus.pending) ...[
                            const SizedBox(height: 24),
                            LoadingButton(
                              label: 'Cancel Parcel',
                              loading: _cancelling,
                              icon: Icons.cancel_outlined,
                              onPressed: _cancel,
                            ),
                          ],
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.icon, required this.lines});
  final String title;
  final IconData icon;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: AppTheme.primary),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            ...lines.map((l) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(l),
                )),
          ],
        ),
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({required this.entry});
  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(Icons.circle, size: 12, color: AppTheme.statusColor(entry.status)),
              Container(width: 2, height: 36, color: Colors.grey.shade300),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ParcelStatusMeta.labelFor(entry.status),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                if (entry.note.isNotEmpty)
                  Text(entry.note, style: TextStyle(color: Colors.grey.shade700)),
                if (entry.location.isNotEmpty)
                  Text(entry.location, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                Text(entry.timestamp,
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
