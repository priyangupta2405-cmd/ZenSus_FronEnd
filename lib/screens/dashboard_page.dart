import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user.dart';
import '../portal/portal_style.dart';
import '../services/auth_service.dart';
import '../services/auth_window.dart';
import '../services/google_auth.dart';
import '../widgets/signed_in_header.dart';
import 'zensus_portal.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.user, required this.project});

  final User user;
  final ProjectAccess project;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _authService = AuthService();
  bool _signingOut = false;
  String? _error;

  Future<void> _signOut() async {
    setState(() {
      _signingOut = true;
      _error = null;
    });
    final result = await _authService.logout(emailId: widget.user.emailId);
    if (!mounted) {
      return;
    }
    if (!result.success && result.message != 'No active login session') {
      setState(() {
        _signingOut = false;
        _error = result.message.isEmpty ? 'Unable to sign out' : result.message;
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
    final project = widget.project;
    return Theme(
      data: Theme.of(context).copyWith(textTheme: GoogleFonts.interTextTheme()),
      child: Scaffold(
        backgroundColor: PortalColors.bg,
        body: Column(
          children: [
            SignedInHeader(user: widget.user, signingOut: _signingOut, onSignOut: _signOut),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: PortalColors.line),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              project.name,
                              style: portalText(
                                size: 32,
                                weight: FontWeight.w800,
                                color: PortalColors.navy,
                                height: 1.15,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              project.organizationName.isEmpty
                                  ? 'Azure dashboard workspace'
                                  : '${project.organizationName} · Azure dashboard',
                              style: portalText(size: 16, color: PortalColors.muted),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              project.description.isEmpty
                                  ? 'This project is ready. Connect Azure resources and monitoring widgets here.'
                                  : project.description,
                              style: portalText(size: 15, color: PortalColors.ink, height: 1.6),
                            ),
                            const SizedBox(height: 20),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                _InfoChip(label: 'Permission', value: project.permission),
                                _InfoChip(label: 'Role', value: project.role),
                                _InfoChip(label: 'Project ID', value: '${project.projectId}'),
                              ],
                            ),
                            const SizedBox(height: 28),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: PortalColors.bg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: PortalColors.line),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  'Dashboard access is granted. Azure monitoring panels can be added to this workspace next.',
                                  style: portalText(size: 15, color: PortalColors.heading, height: 1.6),
                                ),
                              ),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 16),
                              Text(
                                _error!,
                                style: portalText(size: 14, weight: FontWeight.w700, color: const Color(0xFFBA1A1A)),
                              ),
                            ],
                            const SizedBox(height: 20),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Back'),
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PortalColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PortalColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Text(
          '$label: $value',
          style: portalText(size: 13, weight: FontWeight.w700, color: PortalColors.heading),
        ),
      ),
    );
  }
}
