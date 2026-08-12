import 'package:courierservice/addeess/widgets/location_cascade.dart';
import 'package:courierservice/auth/auth_provider.dart';
import 'package:courierservice/entity/parcel_model.dart';
import 'package:courierservice/util/api_client.dart';
import 'package:courierservice/widget/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../providers/customer_provider.dart';

/// Mirrors components/feature/customer/book-parcel-component/book-parcel-component.ts
class BookParcelScreen extends ConsumerStatefulWidget {
  const BookParcelScreen({super.key});

  @override
  ConsumerState<BookParcelScreen> createState() => _BookParcelScreenState();
}

class _BookParcelScreenState extends ConsumerState<BookParcelScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _iAmSender = true;

  final _senderNameCtrl = TextEditingController();
  final _senderPhoneCtrl = TextEditingController();
  final _senderAddressCtrl = TextEditingController();

  final _receiverNameCtrl = TextEditingController();
  final _receiverPhoneCtrl = TextEditingController();
  final _receiverAddressCtrl = TextEditingController();

  final _weightCtrl = TextEditingController(text: '1.0');
  final _descriptionCtrl = TextEditingController();
  final _instructionsCtrl = TextEditingController();
  final _codAmountCtrl = TextEditingController(text: '0');

  String _parcelType = ParcelType.product;
  String _serviceType = ServiceType.standard;
  String _priority = Priority.normal;
  String _paymentMethod = PaymentMethod.cash;

  LocationSelection _origin = const LocationSelection();
  LocationSelection _destination = const LocationSelection();

  double? _estimatedCharge;
  bool _calculating = false;
  bool _submitting = false;
  String? _error;
  ParcelResponse? _successParcel;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    if (user != null && _iAmSender) {
      _senderNameCtrl.text = user.name ?? '';
      _senderPhoneCtrl.text = user.phone ?? '';
    }
  }

  void _toggleSender() {
    setState(() {
      _iAmSender = !_iAmSender;
      final user = ref.read(currentUserProvider);
      if (_iAmSender && user != null) {
        _senderNameCtrl.text = user.name ?? '';
        _senderPhoneCtrl.text = user.phone ?? '';
      } else {
        _senderNameCtrl.clear();
        _senderPhoneCtrl.clear();
      }
    });
  }

  Future<void> _calculateCharge() async {
    final weight = double.tryParse(_weightCtrl.text);
    if (weight == null || weight <= 0) return;

    setState(() => _calculating = true);
    try {
      final codAmount = double.tryParse(_codAmountCtrl.text) ?? 0;
      final charge = await ref.read(parcelRepositoryProvider).calculateCharge(
            weight: weight,
            serviceType: _serviceType,
            codAmount: codAmount,
          );
      if (mounted) setState(() => _estimatedCharge = charge);
    } catch (_) {
      // Non-fatal — price preview only.
    } finally {
      if (mounted) setState(() => _calculating = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_destination.policeStationId == null) {
      setState(() => _error = 'Please select a destination police station.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final customer = await ref.read(currentCustomerProvider.future);

    final dto = ParcelBookRequest(
      customerId: customer?.id,
      senderName: _senderNameCtrl.text.trim(),
      senderPhone: _senderPhoneCtrl.text.trim(),
      senderAddress: _senderAddressCtrl.text.trim(),
      originPoliceStationId: _origin.policeStationId,
      receiverName: _receiverNameCtrl.text.trim(),
      receiverPhone: _receiverPhoneCtrl.text.trim(),
      receiverAddress: _receiverAddressCtrl.text.trim(),
      destinationPoliceStationId: _destination.policeStationId!,
      parcelType: _parcelType,
      weight: double.tryParse(_weightCtrl.text) ?? 0,
      description: _descriptionCtrl.text.trim(),
      specialInstructions: _instructionsCtrl.text.trim(),
      serviceType: _serviceType,
      priority: _priority,
      paymentMethod: _paymentMethod,
      codAmount: double.tryParse(_codAmountCtrl.text) ?? 0,
    );

    try {
      final res = await ref.read(parcelRepositoryProvider).book(dto);
      setState(() => _successParcel = res);
      ref.invalidate(myParcelsProvider);
      ref.invalidate(customerParcelSummaryProvider);
    } catch (e) {
      setState(() => _error = apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _senderNameCtrl.dispose();
    _senderPhoneCtrl.dispose();
    _senderAddressCtrl.dispose();
    _receiverNameCtrl.dispose();
    _receiverPhoneCtrl.dispose();
    _receiverAddressCtrl.dispose();
    _weightCtrl.dispose();
    _descriptionCtrl.dispose();
    _instructionsCtrl.dispose();
    _codAmountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_successParcel != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Parcel Booked')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle,
                    color: Colors.green, size: 64),
                const SizedBox(height: 16),
                Text(
                  'Tracking Code: ${_successParcel!.trackingCode}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Estimated Charge: ৳${_successParcel!.deliveryCharge.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Back to Dashboard'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed('/my-parcels'),
                      child: const Text('View My Parcels'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Book a Parcel')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ErrorBanner(message: _error!),

              const SectionHeader(
                  title: 'Sender', icon: Icons.person_pin_circle_outlined),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('I am the sender'),
                value: _iAmSender,
                onChanged: (_) => _toggleSender(),
              ),
              TextFormField(
                controller: _senderNameCtrl,
                decoration: const InputDecoration(labelText: 'Sender Name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _senderPhoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Sender Phone'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _senderAddressCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Sender Address'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required.' : null,
              ),
              const SizedBox(height: 12),
              const Text('Origin Location (optional — defaults to hub)',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              LocationCascade(onChanged: (sel) => setState(() => _origin = sel)),

              const SectionHeader(
                  title: 'Receiver', icon: Icons.local_shipping_outlined),
              TextFormField(
                controller: _receiverNameCtrl,
                decoration: const InputDecoration(labelText: 'Receiver Name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _receiverPhoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Receiver Phone'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _receiverAddressCtrl,
                maxLines: 2,
                decoration:
                    const InputDecoration(labelText: 'Receiver Address'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required.' : null,
              ),
              const SizedBox(height: 12),
              const Text('Destination Location',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              LocationCascade(
                  onChanged: (sel) => setState(() => _destination = sel)),

              const SectionHeader(
                  title: 'Parcel Details', icon: Icons.inventory_2_outlined),
              _EnumDropdown(
                label: 'Parcel Type',
                value: _parcelType,
                items: ParcelType.values,
                onChanged: (v) => setState(() => _parcelType = v),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _weightCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
                onChanged: (_) => _calculateCharge(),
                validator: (v) {
                  final w = double.tryParse(v ?? '');
                  return (w == null || w <= 0) ? 'Enter a valid weight.' : null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _instructionsCtrl,
                decoration:
                    const InputDecoration(labelText: 'Special Instructions'),
              ),

              const SectionHeader(
                  title: 'Service', icon: Icons.speed_outlined),
              _EnumDropdown(
                label: 'Service Type',
                value: _serviceType,
                items: ServiceType.values,
                onChanged: (v) {
                  setState(() => _serviceType = v);
                  _calculateCharge();
                },
              ),
              const SizedBox(height: 12),
              _EnumDropdown(
                label: 'Priority',
                value: _priority,
                items: Priority.values,
                onChanged: (v) => setState(() => _priority = v),
              ),

              const SectionHeader(
                  title: 'Payment', icon: Icons.payments_outlined),
              _EnumDropdown(
                label: 'Payment Method',
                value: _paymentMethod,
                items: PaymentMethod.values,
                onChanged: (v) => setState(() => _paymentMethod = v),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _codAmountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'COD Amount (৳)'),
                onChanged: (_) => _calculateCharge(),
              ),

              const SizedBox(height: 16),
              if (_calculating)
                const LinearProgressIndicator()
              else if (_estimatedCharge != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Text(
                    'Estimated Delivery Charge: ৳${_estimatedCharge!.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),

              const SizedBox(height: 24),
              LoadingButton(
                label: 'Book Parcel',
                loading: _submitting,
                icon: Icons.send,
                onPressed: _submit,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _EnumDropdown extends StatelessWidget {
  const _EnumDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
