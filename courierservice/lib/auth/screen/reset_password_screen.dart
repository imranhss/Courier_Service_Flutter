

import 'package:courierservice/auth/auth_provider.dart';
import 'package:courierservice/entity/request/ResetPasswordRequest.dart';
import 'package:courierservice/util/api_client.dart';
import 'package:courierservice/widget/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {

  const ResetPasswordScreen({super.key, this.token });

  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();

}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {

  final _formKey = GlobalKey<FormState>();
  late final _tokenCtrl = TextEditingController(text: widget.token ?? '');

  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _showPassword = false;
  bool _loading = false;
  String? _error;
  String? _success;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordCtrl.text != _confirmCtrl.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      final msg = await ref.read(authRepositoryProvider).resetPassword(
        ResetPasswordRequest(
          token: _tokenCtrl.text.trim(),
          newPassword: _passwordCtrl.text,
        ),
      );
      setState(() => _success = msg);
    } catch (e) {
      setState(() => _error = apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }



  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(

                    mainAxisSize: MainAxisSize.min,

                    children: [
                      if (_error != null) ErrorBanner(message: _error!),
                      if (_success != null) SuccessBanner(message: _success!),
                      const Text(
                        "Reset Password",
                        style: TextStyle(
                            color:  Colors.blue,
                            fontSize: 20,
                            fontWeight: FontWeight.bold

                        ),
                      ),

                      TextFormField(
                        controller: _tokenCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Reset Token',
                          prefixIcon: Icon(Icons.vpn_key_outlined),
                        ),
                        validator: (v) =>
                        (v == null || v.isEmpty) ? 'Token is required.' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: !_showPassword,
                        decoration: InputDecoration(
                          labelText: 'New Password',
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
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirmCtrl,
                        obscureText: !_showPassword,
                        decoration: const InputDecoration(
                          labelText: 'Confirm New Password',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Please confirm your password.'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      LoadingButton(
                        label: 'Reset Password',
                        loading: _loading,
                        icon: Icons.check,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

  }
}
