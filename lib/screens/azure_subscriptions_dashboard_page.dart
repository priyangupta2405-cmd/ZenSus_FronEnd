import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user.dart';
import '../portal/portal_style.dart';
import '../services/auth_service.dart';
import '../services/auth_window.dart';
import '../services/google_auth.dart';
import '../widgets/zenaiops_app_header.dart';
import 'zensus_portal.dart';

String formatGraphOrganizationJson(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return '{}';
  }
  try {
    final decoded = jsonDecode(trimmed);
    return const JsonEncoder.withIndent('  ').convert(decoded);
  } catch (_) {
    return trimmed;
  }
}

class AzureSubscriptionsDashboardPage extends StatelessWidget {
  const AzureSubscriptionsDashboardPage({
    super.key,
    required this.user,
    required this.resultJson,
    this.statusMessage,
    this.signingOut = false,
    this.onSignOut,
  });

  final User user;
  final String resultJson;
  final String? statusMessage;
  final bool signingOut;
  final VoidCallback? onSignOut;

  static const pageBg = PortalColors.bg;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(textTheme: GoogleFonts.interTextTheme()),
      child: Scaffold(
        backgroundColor: pageBg,
        body: AzureSubscriptionsDashboardBody(
          user: user,
          resultJson: resultJson,
          statusMessage: statusMessage,
          signingOut: signingOut,
          onSignOut: onSignOut,
        ),
      ),
    );
  }
}

class AzureSubscriptionsDashboardBody extends StatefulWidget {
  const AzureSubscriptionsDashboardBody({
    super.key,
    required this.user,
    required this.resultJson,
    this.statusMessage,
    this.signingOut = false,
    this.onSignOut,
  });

  final User user;
  final String resultJson;
  final String? statusMessage;
  final bool signingOut;
  final VoidCallback? onSignOut;

  @override
  State<AzureSubscriptionsDashboardBody> createState() => _AzureSubscriptionsDashboardBodyState();
}

class _AzureSubscriptionsDashboardBodyState extends State<AzureSubscriptionsDashboardBody> {
  final _authService = AuthService();

  bool get _signingOut => widget.signingOut;

  Future<void> _signOut() async {
    if (widget.onSignOut != null) {
      widget.onSignOut!();
      return;
    }
    final result = await _authService.logout(emailId: widget.user.emailId);
    if (!mounted) {
      return;
    }
    if (!result.success && result.message != 'No active login session') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message.isEmpty ? 'Unable to sign out' : result.message)),
        );
      }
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
    final formattedJson = formatGraphOrganizationJson(widget.resultJson);
    final subtitle = widget.statusMessage?.trim().isNotEmpty == true
        ? widget.statusMessage!.trim()
        : 'GET https://graph.microsoft.com/v1.0/organization';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ZenAiOpsAppHeader(
          userName: ZenAiOpsAppHeader.displayNameFor(widget.user),
          roleLabel: ZenAiOpsAppHeader.roleLabelFor(widget.user),
          signingOut: _signingOut,
          onSignOut: _signOut,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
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
                          'Microsoft Graph organization',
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
                          subtitle,
                          style: portalText(size: 16, color: PortalColors.muted),
                        ),
                        const SizedBox(height: 20),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: PortalColors.bg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: PortalColors.line),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: SelectableText(
                              formattedJson,
                              style: portalText(
                                size: 13,
                                height: 1.55,
                                color: PortalColors.ink,
                              ).copyWith(fontFamily: 'Courier New', fontFamilyFallback: const ['monospace']),
                            ),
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
    );
  }
}