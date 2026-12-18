import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/user.dart';
import '../portal/portal_style.dart';

class SignedInHeader extends StatelessWidget {
  const SignedInHeader({
    super.key,
    required this.user,
    required this.signingOut,
    required this.onSignOut,
  });

  final User user;
  final bool signingOut;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xF0FFFFFF),
            border: Border(bottom: BorderSide(color: PortalColors.line)),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: wide ? 76 : 66,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Flexible(child: _SignedInBrand(dense: !wide)),
                    const Spacer(),
                    if (wide) ...[
                      Text(
                        user.emailId,
                        style: portalText(size: 13.5, weight: FontWeight.w600, color: PortalColors.navLink),
                      ),
                      const SizedBox(width: 8),
                    ],
                    PopupMenuButton<String>(
                      tooltip: 'Profile',
                      enabled: !signingOut,
                      onSelected: (value) {
                        if (value == 'signout') {
                          onSignOut();
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem<String>(
                          enabled: false,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.username.isEmpty ? 'Signed in' : user.username,
                                style: portalText(size: 14, weight: FontWeight.w800, color: PortalColors.navy),
                              ),
                              Text(user.emailId, style: portalText(size: 12.5, color: PortalColors.muted)),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'signout',
                          child: Text('Sign out', style: portalText(size: 14, color: PortalColors.ink)),
                        ),
                      ],
                      icon: const Icon(Icons.account_circle_outlined, color: PortalColors.navy, size: 28),
                    ),
                    TextButton(
                      onPressed: signingOut ? null : onSignOut,
                      child: signingOut
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              'Sign out',
                              style: portalText(size: 14, weight: FontWeight.w700, color: PortalColors.blue),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SignedInBrand extends StatelessWidget {
  const _SignedInBrand({required this.dense});

  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [PortalColors.blue, Color(0xFF4BA6FF)],
            ),
          ),
          child: const Icon(Icons.cloud_outlined, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 11),
        Flexible(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ZensusTech',
                overflow: TextOverflow.ellipsis,
                style: portalText(
                  size: dense ? 16 : 19.5,
                  weight: FontWeight.w800,
                  color: PortalColors.navy,
                  height: 1.1,
                  letterSpacing: -0.4,
                ),
              ),
              if (!dense)
                Text(
                  'CLOUD • SECURITY • FINOPS',
                  overflow: TextOverflow.ellipsis,
                  style: portalText(
                    size: 9.5,
                    weight: FontWeight.w700,
                    color: PortalColors.muted,
                    height: 1.2,
                    letterSpacing: 1.2,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
