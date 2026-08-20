import 'package:courierservice/customer/providers/customer_provider.dart';
import 'package:courierservice/rider/provider/rider_provider.dart';
import 'package:courierservice/them/app_theme.dart';
import 'package:courierservice/util/api_client.dart';
import 'package:courierservice/widget/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../entity/parcel_model.dart';



/// The forward status a rider can move a parcel to next, keyed by its
/// current status. Mirrors the NEXT_STATUS map in rider-deliveries.ts.
class _NextAction {
  const _NextAction(this.status, this.label, this.icon);
  final String status;
  final String label;
  final IconData icon;
}

const Map<String, _NextAction> _nextStatusMap = {
  ParcelStatus.pickedUp:
  _NextAction(ParcelStatus.inTransit, 'Mark In Transit', Icons.local_shipping),
  ParcelStatus.inTransit: _NextAction(
      ParcelStatus.outForDelivery, 'Out for Delivery', Icons.signpost),
  ParcelStatus.outForDelivery: _NextAction(
      ParcelStatus.delivered, 'Mark Delivered', Icons.check_circle),
};

const _statusOptions = <String, String>{
  'ALL': 'All',
  ParcelStatus.assigned: 'Assigned',
  ParcelStatus.pickedUp: 'Picked Up',
  ParcelStatus.inTransit: 'In Transit',
  ParcelStatus.outForDelivery: 'Out for Delivery',
  ParcelStatus.delivered: 'Delivered',
};




class RiderDeliveriesScreen extends ConsumerStatefulWidget {
  const RiderDeliveriesScreen({super.key});

  @override
  ConsumerState<RiderDeliveriesScreen> createState() => _RiderDeliveriesScreenState();
}

class _RiderDeliveriesScreenState extends ConsumerState<RiderDeliveriesScreen> {
  String _searchTerm = '';
  String _selectedStatus = 'ALL';

  List<ParcelResponse> _filter(List<ParcelResponse> parcels) {
    final term = _searchTerm.trim().toLowerCase();
    return parcels.where((p) {
      final matchStatus = _selectedStatus == 'ALL' || p.status == _selectedStatus;
      final matchSearch = term.isEmpty ||
          p.trackingCode.toLowerCase().contains(term) ||
          p.receiverName.toLowerCase().contains(term) ||
          p.receiverPhone.toLowerCase().contains(term);
      return matchStatus && matchSearch;
    }).toList();
  }

  Future<void> _refresh() async {
    ref.invalidate(riderDeliveriesProvider);
  }

  void _openDetail(ParcelResponse parcel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DeliveryDetailSheet(parcel: parcel),
    );
  }


  @override
  Widget build(BuildContext context) {

    final deliveriesAsync = ref.watch(riderDeliveriesProvider);


    return Scaffold(
      appBar: AppBar(
        title: const Text('My Deliveries'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Search + status filter ─────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search tracking code or receiver...',
                suffixIcon: _searchTerm.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _searchTerm = ''),
                ),
              ),
              onChanged: (v) => setState(() => _searchTerm = v),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: _statusOptions.entries.map((e) {
                final selected = _selectedStatus == e.key;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(e.value),
                    selected: selected,
                    selectedColor: AppTheme.danger,
                    labelStyle: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600),
                    onSelected: (_) => setState(() => _selectedStatus = e.key),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),

          // ── List ────────────────────────────────────
          Expanded(
            child: deliveriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ErrorBanner(message: apiErrorMessage(e)),
                      OutlinedButton(onPressed: _refresh, child: const Text('Retry')),
                    ],
                  ),
                ),
              ),
              data: (all) {
                final filtered = _filter(all);
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      all.isEmpty
                          ? 'No deliveries assigned to you yet.'
                          : 'No deliveries match your filter.',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) =>
                        _DeliveryCard(parcel: filtered[i], onTap: _openDetail),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({required this.parcel, required this.onTap});
  final ParcelResponse parcel;
  final void Function(ParcelResponse) onTap;

  @override
  Widget build(BuildContext context) {
    final next = _nextStatusMap[parcel.status];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => onTap(parcel),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(parcel.trackingCode,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.danger,
                          fontFamily: 'monospace')),
                  StatusBadge(status: parcel.status),
                ],
              ),
              const SizedBox(height: 8),
              Text('Deliver to', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
              Text(parcel.receiverName,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(parcel.receiverPhone,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              const Divider(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, size: 15, color: AppTheme.danger),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(parcel.destinationPoliceStation,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                  if (parcel.codAmount != null && parcel.codAmount! > 0)
                    Text('COD ৳${parcel.codAmount!.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                ],
              ),
              if (parcel.status == ParcelStatus.assigned || next != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: parcel.status == ParcelStatus.assigned
                      ? FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: AppTheme.warning, foregroundColor: Colors.black87),
                    onPressed: () => _quickPickup(context, parcel),
                    icon: const Icon(Icons.move_to_inbox, size: 18),
                    label: const Text('Mark Picked Up'),
                  )
                      : FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
                    onPressed: () => _quickAdvance(context, parcel, next!),
                    icon: Icon(next!.icon, size: 18),
                    label: Text(next.label),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared quick-action handlers used by both the card's inline button and
/// the detail sheet, so state stays consistent (Riverpod provider re-fetch).
Future<void> _quickPickup(BuildContext context, ParcelResponse p) async {
  final container = ProviderScope.containerOf(context);
  try {
    final rider = await container.read(currentRiderProvider.future);
    if (rider == null) return;
    await container.read(parcelRepositoryProvider).pickup(p.id, rider.id);
    container.invalidate(riderDeliveriesProvider);
    container.invalidate(riderParcelSummaryProvider);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
    }
  }
}

Future<void> _quickAdvance(
    BuildContext context, ParcelResponse p, _NextAction next) async {
  final container = ProviderScope.containerOf(context);
  try {
    final rider = await container.read(currentRiderProvider.future);
    if (rider == null) return;
    await container.read(parcelRepositoryProvider).updateStatus(
      p.id,
      StatusUpdateRequest(status: next.status, riderId: rider.id),
    );
    container.invalidate(riderDeliveriesProvider);
    container.invalidate(riderParcelSummaryProvider);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
    }
  }
}

/// Bottom-sheet detail panel — mirrors the Angular side-panel: sender/
/// receiver, parcel info, tracking history, note/location inputs and the
/// pickup / advance-status / return actions.
class _DeliveryDetailSheet extends ConsumerStatefulWidget {
  const _DeliveryDetailSheet({required this.parcel});
  final ParcelResponse parcel;

  @override
  ConsumerState<_DeliveryDetailSheet> createState() =>
      _DeliveryDetailSheetState();
}

class _DeliveryDetailSheetState extends ConsumerState<_DeliveryDetailSheet> {
  late ParcelResponse _parcel;
  final _noteController = TextEditingController();
  final _locationController = TextEditingController();
  bool _updating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _parcel = widget.parcel;
  }

  @override
  void dispose() {
    _noteController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  bool get _canReturn => _parcel.status == ParcelStatus.outForDelivery;
  _NextAction? get _next => _nextStatusMap[_parcel.status];

  Future<void> _run(Future<ParcelResponse> Function(int riderId) action) async {
    setState(() {
      _updating = true;
      _error = null;
    });
    try {
      final rider = await ref.read(currentRiderProvider.future);
      if (rider == null) throw Exception('Rider profile not found.');
      final updated = await action(rider.id);
      setState(() {
        _parcel = updated;
        _noteController.clear();
        _locationController.clear();
      });
      ref.invalidate(riderDeliveriesProvider);
      ref.invalidate(riderParcelSummaryProvider);
    } catch (e) {
      setState(() => _error = apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _markPickedUp() => _run((riderId) => ref
      .read(parcelRepositoryProvider)
      .pickup(_parcel.id, riderId,
      note: _noteController.text, location: _locationController.text));

  Future<void> _advance() {
    final next = _next;
    if (next == null) return Future.value();
    return _run((riderId) => ref.read(parcelRepositoryProvider).updateStatus(
      _parcel.id,
      StatusUpdateRequest(
        status: next.status,
        riderId: riderId,
        note: _noteController.text.isEmpty ? null : _noteController.text,
        location: _locationController.text.isEmpty
            ? null
            : _locationController.text,
      ),
    ));
  }

  Future<void> _markReturned() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mark as Returned'),
        content: Text('Mark parcel ${_parcel.trackingCode} as returned?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Yes, return')),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run((riderId) => ref.read(parcelRepositoryProvider).updateStatus(
      _parcel.id,
      StatusUpdateRequest(
        status: ParcelStatus.returned,
        riderId: riderId,
        note: _noteController.text.isEmpty ? null : _noteController.text,
        location: _locationController.text.isEmpty
            ? null
            : _locationController.text,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final showActions =
        _parcel.status == ParcelStatus.assigned || _next != null || _canReturn;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
                decoration: const BoxDecoration(
                  color: AppTheme.danger,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Delivery Details',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                          const SizedBox(height: 2),
                          Text(_parcel.trackingCode,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontFamily: 'monospace',
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    Center(child: StatusBadge(status: _parcel.status)),
                    if ((_parcel.estimatedDelivery ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          'Est. delivery: ${_parcel.estimatedDelivery}',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _AddressBlock(
                            title: 'PICK UP FROM',
                            name: _parcel.senderName,
                            phone: _parcel.senderPhone,
                            address: _parcel.senderAddress,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _AddressBlock(
                            title: 'DELIVER TO',
                            name: _parcel.receiverName,
                            phone: _parcel.receiverPhone,
                            address: _parcel.receiverAddress,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _kv('Type', _parcel.parcelType),
                          _kv('Weight', '${_parcel.weight} kg'),
                          _kv('Payment', _parcel.paymentMethod),
                          _kv('COD', '৳ ${_parcel.codAmount ?? 0}'),
                          if (_parcel.specialInstructions.isNotEmpty)
                            _kv('Note', _parcel.specialInstructions),
                        ],
                      ),
                    ),
                    if (_parcel.history.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text('TRACKING HISTORY',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Colors.grey.shade600)),
                      const SizedBox(height: 10),
                      ..._parcel.history.reversed.map((h) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.circle,
                                size: 10,
                                color: AppTheme.statusColor(h.status)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(h.status,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13)),
                                  if (h.note.isNotEmpty)
                                    Text(h.note,
                                        style: TextStyle(
                                            color: Colors.grey.shade700,
                                            fontSize: 12)),
                                  Text(
                                    [
                                      h.timestamp,
                                      if (h.location.isNotEmpty) h.location,
                                    ].join(' — '),
                                    style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      ErrorBanner(message: _error!),
                    ],
                    if (showActions) ...[
                      const SizedBox(height: 10),
                      TextField(
                        controller: _noteController,
                        decoration: const InputDecoration(
                          labelText: 'Note (optional)',
                          hintText: 'e.g. Receiver was home',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Location (optional)',
                          hintText: 'e.g. Mirpur-1, Dhaka',
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_parcel.status == ParcelStatus.assigned)
                        LoadingButton(
                          label: 'Mark Picked Up',
                          loading: _updating,
                          icon: Icons.move_to_inbox,
                          onPressed: _markPickedUp,
                        ),
                      if (_next != null) ...[
                        if (_parcel.status == ParcelStatus.assigned) const SizedBox(height: 10),
                        LoadingButton(
                          label: _next!.label,
                          loading: _updating,
                          icon: _next!.icon,
                          onPressed: _advance,
                        ),
                      ],
                      if (_canReturn) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _updating ? null : _markReturned,
                            icon: const Icon(Icons.assignment_return),
                            label: const Text('Mark as Returned'),
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _kv(String k, String v) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: RichText(
      text: TextSpan(
        style: const TextStyle(color: Colors.black87, fontSize: 13),
        children: [
          TextSpan(text: '$k: ', style: TextStyle(color: Colors.grey.shade600)),
          TextSpan(text: v, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    ),
  );
}

class _AddressBlock extends StatelessWidget {
  const _AddressBlock({
    required this.title,
    required this.name,
    required this.phone,
    required this.address,
  });

  final String title;
  final String name;
  final String phone;
  final String address;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Text(name,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          Text(phone, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          Text(address, style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
        ],
      ),
    );
  }
}

