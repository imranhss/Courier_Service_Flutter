import 'dart:io';

import 'package:courierservice/addeess/widgets/location_cascade.dart';
import 'package:courierservice/entity/customer_model.dart';
import 'package:courierservice/util/api_client.dart';
import 'package:courierservice/util/api_constants.dart';
import 'package:courierservice/widget/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/customer_provider.dart';

/// Mirrors components/feature/customer/customer-profile-component/customer-profile-component.ts
class CustomerProfileScreen extends ConsumerStatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  ConsumerState<CustomerProfileScreen> createState() =>
      _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends ConsumerState<CustomerProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();

  String _gender = 'MALE';
  String _dob = '';

  bool _changePassword = false;
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  bool _showPassword = false;

  LocationSelection _location = const LocationSelection();
  bool _editingLocation = false;
  File? _imageFile;

  CustomerResponseModel? _customer;
  bool _initialized = false;
  bool _saving = false;
  String? _error;
  String? _success;

  void _hydrate(CustomerResponseModel c) {
    if (_initialized) return;
    _initialized = true;
    _customer = c;
    _nameCtrl.text = c.name;
    _emailCtrl.text = c.email;
    _phoneCtrl.text = c.phone;
    _gender = c.gender.isNotEmpty ? c.gender : 'MALE';
    _dob = c.dob;
    _streetCtrl.text = c.address;
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    DateTime initial = DateTime(now.year - 20);
    if (_dob.isNotEmpty) {
      final parsed = DateTime.tryParse(_dob);
      if (parsed != null) initial = parsed;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1920),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _dob = '${picked.year.toString().padLeft(4, '0')}-'
            '${picked.month.toString().padLeft(2, '0')}-'
            '${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _save() async {
    if (_customer?.id == null) return;
    if (!_formKey.currentState!.validate()) return;

    if (_changePassword && _newPasswordCtrl.text != _confirmPasswordCtrl.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
      _success = null;
    });

    // If the location cascade wasn't touched, keep the existing address /
    // police station; otherwise rebuild the address string, mirroring
    // generateFullAddress() in the Angular component.
    final address = _editingLocation && _location.isComplete
        ? [
            _streetCtrl.text,
            _location.policeStationName,
            _location.districtName,
            _location.divisionName,
            _location.countryName,
          ].where((p) => p != null && p.trim().isNotEmpty).join(', ')
        : _streetCtrl.text.trim().isEmpty
            ? _customer!.address
            : _streetCtrl.text.trim();

    final updated = CustomerModel(
      id: _customer!.id,
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      password: _changePassword ? _newPasswordCtrl.text : '',
      address: address,
      gender: _gender,
      dob: _dob,
      policeStationId: _editingLocation && _location.policeStationId != null
          ? _location.policeStationId!
          : _customer!.policeStationId,
    );

    try {
      final res = await ref
          .read(customerRepositoryProvider)
          .update(_customer!.id!, updated, _imageFile);
      setState(() {
        _customer = res;
        _success = 'Profile updated successfully.';
        _changePassword = false;
        _newPasswordCtrl.clear();
        _confirmPasswordCtrl.clear();
      });
      ref.invalidate(currentCustomerProvider);
    } catch (e) {
      setState(() => _error = apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customerAsync = ref.watch(currentCustomerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: customerAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load profile: $e')),
        data: (customer) {
          if (customer == null) {
            return const Center(child: Text('No profile found.'));
          }
          _hydrate(customer);

          final imageUrl = customer.image.isNotEmpty
              ? '${ApiConstants.imgUrl}customer/${customer.image}'
              : null;
print(imageUrl);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) ErrorBanner(message: _error!),
                  if (_success != null) SuccessBanner(message: _success!),

                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: _imageFile != null
                              ? FileImage(_imageFile!) as ImageProvider
                              : (imageUrl != null
                                  ? NetworkImage(imageUrl)
                                  : null),
                          child: (_imageFile == null && imageUrl == null)
                              ? const Icon(Icons.person,
                                  size: 42, color: Colors.grey)
                              : null,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: InkWell(
                            onTap: _pickImage,
                            child: const CircleAvatar(
                              radius: 16,
                              child: Icon(Icons.edit, size: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SectionHeader(
                      title: 'Account Details', icon: Icons.badge_outlined),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required.'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Enter a valid email.'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Phone'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Phone is required.'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: _pickDob,
                    child: InputDecorator(
                      decoration:
                          const InputDecoration(labelText: 'Date of Birth'),
                      child: Text(_dob.isEmpty ? 'Select date' : _dob),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'MALE', label: Text('Male')),
                      ButtonSegment(value: 'FEMALE', label: Text('Female')),
                      ButtonSegment(value: 'OTHER', label: Text('Other')),
                    ],
                    selected: {_gender},
                    onSelectionChanged: (s) =>
                        setState(() => _gender = s.first),
                  ),

                  const SectionHeader(
                      title: 'Address', icon: Icons.home_outlined),
                  Text(
                    'Current: ${customer.fullAddress ?? customer.address}',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _streetCtrl,
                    maxLines: 2,
                    decoration:
                        const InputDecoration(labelText: 'Street / Area'),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _editingLocation = !_editingLocation),
                    icon: Icon(_editingLocation
                        ? Icons.expand_less
                        : Icons.expand_more),
                    label: Text(_editingLocation
                        ? 'Hide location change'
                        : 'Change police station / district / division / country'),
                  ),
                  if (_editingLocation)
                    LocationCascade(
                      onChanged: (sel) => setState(() => _location = sel),
                    ),

                  const SectionHeader(
                      title: 'Password', icon: Icons.lock_outline),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Change password'),
                    value: _changePassword,
                    onChanged: (v) => setState(() => _changePassword = v),
                  ),
                  if (_changePassword) ...[
                    TextFormField(
                      controller: _newPasswordCtrl,
                      obscureText: !_showPassword,
                      decoration: InputDecoration(
                        labelText: 'New Password',
                        suffixIcon: IconButton(
                          icon: Icon(_showPassword
                              ? Icons.visibility_off
                              : Icons.visibility),
                          onPressed: () =>
                              setState(() => _showPassword = !_showPassword),
                        ),
                      ),
                      validator: (v) => (_changePassword &&
                              (v == null || v.length < 6))
                          ? 'Password must be at least 6 characters.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _confirmPasswordCtrl,
                      obscureText: !_showPassword,
                      decoration: const InputDecoration(
                          labelText: 'Confirm New Password'),
                    ),
                  ],

                  const SizedBox(height: 24),
                  LoadingButton(
                    label: 'Save Changes',
                    loading: _saving,
                    icon: Icons.save_outlined,
                    onPressed: _save,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
