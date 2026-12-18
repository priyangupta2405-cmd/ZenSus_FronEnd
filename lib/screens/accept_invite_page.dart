import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/zensus_frame.dart';
import 'sign_in_page.dart';

class AcceptInvitePage extends StatefulWidget {
  const AcceptInvitePage({super.key, this.emailId = ''});

  final String emailId;

  @override
  State<AcceptInvitePage> createState() => _AcceptInvitePageState();
}

class _AcceptInvitePageState extends State<AcceptInvitePage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _employeeController = TextEditingController();
  final _authService = AuthService();
  bool _loading = false;
  bool _createAccount = false;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.emailId;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _employeeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _info = null;
    });
    final result = await _authService.acceptInvite(
      email: _emailController.text,
      code: _codeController.text,
      username: _createAccount ? _usernameController.text : null,
      password: _createAccount ? _passwordController.text : null,
      confirmPassword: _createAccount ? _confirmController.text : null,
      employeeId: _employeeController.text,
    );
    if (!mounted) {
      return;
    }
    setState(() => _loading = false);
    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message)));
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const SignInPage()),
        (route) => false,
      );
      return;
    }
    setState(() => _error = result.message);
  }

  @override
  Widget build(BuildContext context) {
    return ZensusFrame(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty || !value.contains('@')) {
                  return 'Enter the invited email';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _codeController,
              decoration: const InputDecoration(labelText: 'Invite code'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().length != 6) {
                  return 'Enter the 6-digit invite code';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Create a new account with this invite'),
              value: _createAccount,
              onChanged: _loading
                  ? null
                  : (value) => setState(() {
                        _createAccount = value;
                      }),
            ),
            if (_createAccount) ...[
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
                validator: (value) {
                  if (!_createAccount) {
                    return null;
                  }
                  if (value == null || value.trim().isEmpty) {
                    return 'Username is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (value) {
                  if (!_createAccount) {
                    return null;
                  }
                  if (value == null || value.length < 6) {
                    return 'Use at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Retype password'),
                validator: (value) {
                  if (!_createAccount) {
                    return null;
                  }
                  if (value != _passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _employeeController,
                decoration: const InputDecoration(labelText: 'Employee ID (optional)'),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Color(0xFFBA1A1A), fontWeight: FontWeight.w700)),
            ],
            if (_info != null) ...[
              const SizedBox(height: 12),
              Text(_info!),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: Text(_loading ? 'Accepting...' : 'Accept invite'),
            ),
          ],
        ),
      ),
    );
  }
}
