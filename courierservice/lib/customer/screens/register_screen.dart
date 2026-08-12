import 'dart:io';

import 'package:courierservice/addeess/widgets/location_cascade.dart';
import 'package:courierservice/entity/customer_model.dart';
import 'package:courierservice/util/api_client.dart';
import 'package:courierservice/widget/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';


import '../providers/customer_provider.dart';

/// Mirrors components/feature/customer/add-customer/add-customer.ts + .html
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  DateTime? _dob;
  String _gender = 'MALE';

  LocationSelection _location = const LocationSelection();
  File? _imageFile;

  bool _showPassword = false;
  bool _showConfirm = false;
  bool _loading = false;
  String? _error;

  String get _generatedAddress {
    final parts = [
      _streetCtrl.text,
      _location.policeStationName,
      _location.districtName,
      _location.divisionName,
      _location.countryName,
    ].where((p) => p != null && p.trim().isNotEmpty).toList();
    return parts.join(', ');
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20),
      firstDate: DateTime(1920),
      lastDate: now,
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordCtrl.text != _confirmCtrl.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    if (!_location.isComplete) {
      setState(() => _error = 'Please select your full location.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final customer = CustomerModel(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      password: _passwordCtrl.text,
      address: _generatedAddress,
      gender: _gender,
      dob: _dob == null
          ? ''
          : '${_dob!.year.toString().padLeft(4, '0')}-'
              '${_dob!.month.toString().padLeft(2, '0')}-'
              '${_dob!.day.toString().padLeft(2, '0')}',
      policeStationId: _location.policeStationId!,
    );

    try {
      await ref
          .read(customerRepositoryProvider)
          .create(customer, _imageFile);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration successful! Please log in.')),
      );
      Navigator.of(context).pushReplacementNamed('/login');
    } catch (e) {
      setState(() => _error = apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _streetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customer Registration')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ErrorBanner(message: _error!),

              const SectionHeader(
                  title: 'Account Details', icon: Icons.badge_outlined),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required.' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Enter a valid email address.'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  prefixIcon: Icon(Icons.phone_outlined),
                  hintText: '01XXXXXXXXX',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Phone number is required.'
                    : null,
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDob,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(
                    _dob == null
                        ? 'Select date'
                        : '${_dob!.year}-${_dob!.month.toString().padLeft(2, '0')}-${_dob!.day.toString().padLeft(2, '0')}',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: !_showPassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_showPassword
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                  ),
                ),
                validator: (v) => (v == null || v.length < 6)
                    ? 'Password must be at least 6 characters.'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _confirmCtrl,
                obscureText: !_showConfirm,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                        _showConfirm ? Icons.visibility_off : Icons.visibility),
                    onPressed: () =>
                        setState(() => _showConfirm = !_showConfirm),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Please confirm password.' : null,
              ),
              const SizedBox(height: 14),
              const Text('Gender', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                      value: 'MALE',
                      label: Text('Male'),
                      icon: Icon(Icons.male)),
                  ButtonSegment(
                      value: 'FEMALE',
                      label: Text('Female'),
                      icon: Icon(Icons.female)),
                  ButtonSegment(
                      value: 'OTHER',
                      label: Text('Other'),
                      icon: Icon(Icons.transgender)),
                ],
                selected: {_gender},
                onSelectionChanged: (s) => setState(() => _gender = s.first),
              ),

              const SectionHeader(
                  title: 'Location', icon: Icons.location_on_outlined),
              LocationCascade(
                onChanged: (sel) => setState(() => _location = sel),
              ),

              const SectionHeader(
                  title: 'Address', icon: Icons.home_outlined),
              TextFormField(
                controller: _streetCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Address (Street / Area)',
                  hintText: 'House no, Road, Area',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _generatedAddress.isEmpty
                      ? 'Type your address and select location above to auto-generate'
                      : _generatedAddress,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),

              const SectionHeader(
                  title: 'Photo', icon: Icons.camera_alt_outlined),
              Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage:
                        _imageFile != null ? FileImage(_imageFile!) : null,
                    child: _imageFile == null
                        ? const Icon(Icons.person, size: 36, color: Colors.grey)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.upload_outlined),
                    label: const Text('Choose Photo'),
                  ),
                ],
              ),

              const SizedBox(height: 28),
              LoadingButton(
                label: 'Create Account',
                loading: _loading,
                icon: Icons.check_circle_outline,
                onPressed: _register,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
