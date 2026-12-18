import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/zensus_frame.dart';
import 'sign_in_page.dart';
import 'verify_email_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _organizationNameController = TextEditingController();
  final _employeeIdController = TextEditingController();
  final _authService = AuthService();
  final _userTypes = const ['Individual', 'Organization'];
  String _userType = 'Individual';
  List<String> _services = AuthService.cachedSubscriptionNames ?? const [];
  String? _serviceOfInterest;
  bool _loadingServices = AuthService.cachedSubscriptionNames == null;
  String? _servicesError;
  bool _loading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (_loadingServices) {
      _loadServices();
    }
  }

  Future<void> _loadServices() async {
    final result = await _authService.subscriptionNames();
    if (!mounted) {
      return;
    }
    setState(() {
      _loadingServices = false;
      _services = result.names;
      _servicesError = result.success ? null : result.message;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _organizationNameController.dispose();
    _employeeIdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _serviceOfInterest == null) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await _authService.signup(
      username: _nameController.text,
      emailId: _emailController.text,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      userType: _userType,
      serviceOfInterest: _serviceOfInterest!,
      organizationName: _userType == 'Organization'
          ? _organizationNameController.text
          : null,
      employeeId: _userType == 'Organization' ? _employeeIdController.text : null,
    );
    if (!mounted) {
      return;
    }
    setState(() => _loading = false);
    if (result.success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => VerifyEmailPage(emailId: _emailController.text.trim()),
        ),
      );
      return;
    }
    setState(() => _error = result.message);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ZensusFrame(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Create an account',
              style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Join ZensusTech as an individual or an organization.',
              style: textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 28),
            TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email is required';
                      }
                      if (!value.contains('@')) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    decoration: InputDecoration(
                      labelText: 'Retype password',
                      suffixIcon: IconButton(
                        tooltip: _obscureConfirmPassword ? 'Show password' : 'Hide password',
                        onPressed: () {
                          setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                        },
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Retype password is required';
                      }
                      if (value != _passwordController.text) {
                        return 'Password and retype password do not match';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_loadingServices)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    )
                  else if (_servicesError != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _servicesError!,
                          style: TextStyle(color: Theme.of(context).colorScheme.error),
                        ),
                        TextButton(
                          onPressed: _loading
                              ? null
                              : () {
                                  setState(() {
                                    _loadingServices = true;
                                    _servicesError = null;
                                  });
                                  _loadServices();
                                },
                          child: const Text('Try again'),
                        ),
                      ],
                    )
                  else
                    DropdownButtonFormField<String>(
                      key: ValueKey(_serviceOfInterest),
                      initialValue: _serviceOfInterest,
                      decoration: const InputDecoration(labelText: 'Service of interest'),
                      hint: const Text('Select a service'),
                      items: [
                        for (final name in _services)
                          DropdownMenuItem(value: name, child: Text(name)),
                      ],
                      onChanged: _loading
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _serviceOfInterest = value);
                              }
                            },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Service of interest is required';
                        }
                        return null;
                      },
                    ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _userType,
                    decoration: const InputDecoration(labelText: 'User Type'),
                    items: _userTypes
                        .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _userType = value);
                      }
                    },
                  ),
                  if (_userType == 'Organization') ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _organizationNameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Organization Name'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Organization name is required';
                        }
                        if (value.trim().length > 150) {
                          return 'Organization name is too long';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _employeeIdController,
                      decoration: const InputDecoration(labelText: 'Employee ID'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Employee ID is required';
                        }
                        if (value.trim().length > 100) {
                          return 'Employee ID is too long';
                        }
                        return null;
                      },
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 24),
            FilledButton(
              onPressed: _loading || _loadingServices || _services.isEmpty ? null : _submit,
              child: _loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Sign Up'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _loading
                  ? null
                  : () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const SignInPage()),
                      );
                    },
              child: const Text('Already have an account? Sign in'),
            ),
          ],
        ),
      ),
    );
  }
}
