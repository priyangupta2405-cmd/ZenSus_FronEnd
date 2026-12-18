import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user.dart';
import '../portal/portal_style.dart';
import '../services/auth_service.dart';
import '../services/auth_window.dart';
import '../services/google_auth.dart';
import '../widgets/signed_in_header.dart';
import 'zensus_portal.dart';

class SubscriptionEndedPage extends StatefulWidget {
  const SubscriptionEndedPage({super.key, required this.user});

  final User user;

  @override
  State<SubscriptionEndedPage> createState() => _SubscriptionEndedPageState();
}

class _SubscriptionEndedPageState extends State<SubscriptionEndedPage> {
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
    } catch (_) {
      // The server session is already closed.
    }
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
    final user = widget.user;
    final membership = user.primaryMembership;
    final endedOn = membership?.subscription?.endedAt.isNotEmpty == true
        ? membership!.subscription!.endedAt
        : (user.subscriptionEndAt.isEmpty ? 'the subscription end date' : user.subscriptionEndAt);
    final orgName = membership?.organizationName.isNotEmpty == true
        ? membership!.organizationName
        : 'your organization';
    return Theme(
      data: Theme.of(context).copyWith(textTheme: GoogleFonts.interTextTheme()),
      child: Scaffold(
        backgroundColor: PortalColors.bg,
        body: Column(
          children: [
            SignedInHeader(user: user, signingOut: _signingOut, onSignOut: _signOut),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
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
                              'Your subscription has ended',
                              style: portalText(
                                size: 32,
                                weight: FontWeight.w800,
                                color: PortalColors.navy,
                                height: 1.15,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Sign-in is complete, but the subscription for $orgName ended on $endedOn. The login time is after the organization subscription end date.',
                              style: portalText(size: 16, color: PortalColors.muted, height: 1.6),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Use Sign out in the header to leave this account.',
                              style: portalText(size: 15, weight: FontWeight.w700, color: const Color(0xFFBA1A1A), height: 1.5),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _error!,
                                style: portalText(size: 14, weight: FontWeight.w700, color: const Color(0xFFBA1A1A)),
                              ),
                            ],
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
