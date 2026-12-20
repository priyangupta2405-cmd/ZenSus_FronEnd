import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user.dart';
import '../portal/portal_style.dart';
import '../services/auth_service.dart';
import '../services/auth_window.dart';
import '../services/google_auth.dart';
import '../widgets/signed_in_header.dart';
import 'azure_subscriptions_dashboard_page.dart';
import 'zensus_portal.dart';

class AzureDeepScanConnectionPage extends StatefulWidget {
  const AzureDeepScanConnectionPage({
    super.key,
    required this.user,
    this.autoTestStoredCredentials = false,
  });

  final User user;
  final bool autoTestStoredCredentials;

  @override
  State<AzureDeepScanConnectionPage> createState() =>
      _AzureDeepScanConnectionPageState();
}

class _AzureDeepScanConnectionPageState
    extends State<AzureDeepScanConnectionPage> {
  final _formKey = GlobalKey<FormState>();
  final _tenantController = TextEditingController();
  final _clientIdController = TextEditingController();
  final _clientSecretController = TextEditingController();
  final _authService = AuthService();

  late User _user;
  bool _obscureSecret = true;
  bool _testing = false;
  bool _signingOut = false;
  bool _showForm = true;
  String? _busyMessage;
  String? _errorMessage;
  String? _tenantDashboardJson;
  String? _tenantDashboardMessage;
  List<AzureSubscription> _azureSubscriptions = const [];

  OrganizationMembership? get _membership => _user.primaryMembership;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _showForm = !widget.autoTestStoredCredentials;
    _prefillFromMembership();
    if (widget.autoTestStoredCredentials) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _testStoredCredentials(),
      );
    }
  }

  void _prefillFromMembership() {
    final membership = _membership;
    if (membership == null) {
      return;
    }
    if (membership.tenantId != null && membership.tenantId!.isNotEmpty) {
      _tenantController.text = membership.tenantId!;
    }
    if (membership.clientId != null && membership.clientId!.isNotEmpty) {
      _clientIdController.text = membership.clientId!;
    }
  }

  @override
  void dispose() {
    _tenantController.dispose();
    _clientIdController.dispose();
    _clientSecretController.dispose();
    super.dispose();
  }

  Future<void> _testStoredCredentials() async {
    final membership = _membership;
    if (membership == null) {
      setState(() {
        _showForm = true;
        _errorMessage = 'No organization membership found for this account.';
      });
      return;
    }
    await _runTest(useStoredCredentials: true);
  }

  Future<void> _testFromForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await _runTest(useStoredCredentials: false);
  }

  Future<void> _runTest({required bool useStoredCredentials}) async {
    final membership = _membership;
    if (membership == null || _testing) {
      return;
    }
    setState(() {
      _testing = true;
      _errorMessage = null;
      _showForm = useStoredCredentials ? false : _showForm;
      _busyMessage = useStoredCredentials
          ? 'Verifying your saved Azure connection…'
          : 'Testing Azure connection…';
    });

    final result = await _authService.testAzureConnection(
      email: _user.emailId,
      organizationId: membership.organizationId,
      useStoredCredentials: useStoredCredentials,
      tenantId: _tenantController.text,
      clientId: _clientIdController.text,
      clientSecret: _clientSecretController.text,
    );

    if (!mounted) {
      return;
    }

    if (!result.success || result.accessToken.isEmpty) {
      setState(() {
        _testing = false;
        _busyMessage = null;
        _errorMessage = result.message.isEmpty
            ? 'Azure connection failed.'
            : result.message;
        _showForm = true;
        if (!useStoredCredentials) {
          _clientSecretController.clear();
        }
      });
      return;
    }

    if (result.user != null) {
      _user = result.user!;
    }

    setState(() {
      _showForm = false;
      _busyMessage = 'Loading organization from Microsoft Graph…';
    });

    final orgResult = await _authService.fetchGraphOrganization(
      email: _user.emailId,
      organizationId: membership.organizationId,
      accessToken: result.accessToken,
    );

    if (!mounted) {
      return;
    }

    if (!orgResult.success) {
      setState(() {
        _testing = false;
        _busyMessage = null;
        _showForm = true;
        _errorMessage = orgResult.message.isEmpty
            ? 'Unable to load organization from Microsoft Graph.'
            : orgResult.message;
        if (!useStoredCredentials) {
          _clientSecretController.clear();
        }
      });
      return;
    }

    final payload = orgResult.resultJson.trim().isEmpty
        ? '{}'
        : orgResult.resultJson;
    final subscriptionsResult = await _authService.fetchAzureSubscriptions(
      email: _user.emailId,
      organizationId: membership.organizationId,
      useStoredCredentials: true,
    );

    final subscriptionStatusMessage = !subscriptionsResult.success
        ? (subscriptionsResult.message.isNotEmpty
              ? subscriptionsResult.message
              : 'Unable to load Azure subscriptions.')
        : subscriptionsResult.subscriptions.isEmpty
        ? 'No Azure subscriptions were returned for this account.'
        : null;

    if (!mounted) {
      return;
    }

    setState(() {
      _testing = false;
      _busyMessage = null;
      _tenantDashboardJson = payload;
      _tenantDashboardMessage = subscriptionStatusMessage;
      _azureSubscriptions = subscriptionsResult.subscriptions;
    });
  }

  Future<void> _signOut() async {
    setState(() {
      _signingOut = true;
      _errorMessage = null;
    });
    final result = await _authService.logout(emailId: _user.emailId);
    if (!mounted) {
      return;
    }
    if (!result.success && result.message != 'No active login session') {
      setState(() {
        _signingOut = false;
        _errorMessage = result.message.isEmpty
            ? 'Unable to sign out'
            : result.message;
      });
      return;
    }
    try {
      await GoogleAuth.signOut();
    } catch (_) {}
    if (!mounted) {
      return;
    }
    if (AuthWindow.separate) {
      await AuthWindow.close();
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const ZensusPortal()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboardJson = _tenantDashboardJson;
    final showingDashboard = dashboardJson != null;

    return Theme(
      data: Theme.of(context).copyWith(textTheme: GoogleFonts.interTextTheme()),
      child: Scaffold(
        backgroundColor: PortalColors.bg,
        body: showingDashboard
            ? AzureSubscriptionsDashboardBody(
                user: _user,
                resultJson: dashboardJson,
                subscriptions: _azureSubscriptions,
                statusMessage: _tenantDashboardMessage,
                signingOut: _signingOut,
                onSignOut: _signOut,
              )
            : Column(
                children: [
                  SignedInHeader(
                    user: _user,
                    signingOut: _signingOut,
                    onSignOut: _signOut,
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 36,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: _AzureConnectionCard(
                            formKey: _formKey,
                            showForm: _showForm,
                            testing: _testing,
                            tenantController: _tenantController,
                            clientIdController: _clientIdController,
                            clientSecretController: _clientSecretController,
                            obscureSecret: _obscureSecret,
                            errorMessage: _errorMessage,
                            busyMessage: _busyMessage,
                            onToggleSecret: () => setState(
                              () => _obscureSecret = !_obscureSecret,
                            ),
                            onTest: _testFromForm,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _AzureConnectionCard extends StatelessWidget {
  const _AzureConnectionCard({
    required this.formKey,
    required this.showForm,
    required this.testing,
    required this.tenantController,
    required this.clientIdController,
    required this.clientSecretController,
    required this.obscureSecret,
    required this.errorMessage,
    required this.busyMessage,
    required this.onToggleSecret,
    required this.onTest,
  });

  final GlobalKey<FormState> formKey;
  final bool showForm;
  final bool testing;
  final TextEditingController tenantController;
  final TextEditingController clientIdController;
  final TextEditingController clientSecretController;
  final bool obscureSecret;
  final String? errorMessage;
  final String? busyMessage;
  final VoidCallback onToggleSecret;
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PortalColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140B1F3A),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: PortalColors.blue,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: Text(
                'Test Connection',
                style: portalText(
                  size: 18,
                  weight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (testing && !showForm) ...[
                    const Center(child: CircularProgressIndicator()),
                    const SizedBox(height: 16),
                    Text(
                      busyMessage ?? 'Loading…',
                      textAlign: TextAlign.center,
                      style: portalText(size: 14, color: PortalColors.muted),
                    ),
                  ] else ...[
                    if (showForm) ...[
                      Text(
                        'Enter your Azure app credentials to connect this organization. After a successful connection, they are stored securely and reused on future sign-ins to load your subscriptions.',
                        style: portalText(
                          size: 13,
                          color: PortalColors.muted,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _AzureField(
                              label: 'Tenant ID',
                              hint: 'Enter Tenant ID',
                              controller: tenantController,
                              enabled: !testing,
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Tenant ID is required'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            _AzureField(
                              label: 'Client ID',
                              hint: 'Enter Client ID',
                              controller: clientIdController,
                              enabled: !testing,
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Client ID is required'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            _AzureField(
                              label: 'Client Secret',
                              hint: 'Enter Client Secret',
                              controller: clientSecretController,
                              enabled: !testing,
                              obscure: obscureSecret,
                              suffix: IconButton(
                                tooltip: obscureSecret
                                    ? 'Show secret'
                                    : 'Hide secret',
                                onPressed: testing ? null : onToggleSecret,
                                icon: Icon(
                                  obscureSecret
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: PortalColors.muted,
                                ),
                              ),
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? 'Client Secret is required'
                                  : null,
                            ),
                            const SizedBox(height: 20),
                            OutlinedButton(
                              onPressed: testing ? null : onTest,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: PortalColors.ink,
                                side: const BorderSide(
                                  color: PortalColors.outlineBorder,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: testing
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'Test Connection',
                                      style: portalText(
                                        size: 15,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEDEE),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFF5C2C7)),
                        ),
                        child: Text(
                          errorMessage!,
                          style: portalText(
                            size: 14,
                            weight: FontWeight.w600,
                            color: const Color(0xFFBA1A1A),
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AzureField extends StatelessWidget {
  const _AzureField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.enabled,
    required this.validator,
    this.obscure = false,
    this.suffix,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final String? Function(String?) validator;
  final bool obscure;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: portalText(
            size: 13,
            weight: FontWeight.w600,
            color: PortalColors.heading,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: enabled,
          obscureText: obscure,
          validator: validator,
          style: portalText(size: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: portalText(size: 15, color: PortalColors.unavailable),
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: PortalColors.fieldBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: PortalColors.fieldBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: PortalColors.blue,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
