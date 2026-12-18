import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/user.dart';
import '../portal/portal_style.dart';

/// Dark ZenAiOps™ app bar (marketing dashboard reference).
class ZenAiOpsAppHeader extends StatelessWidget {
  const ZenAiOpsAppHeader({
    super.key,
    required this.userName,
    required this.roleLabel,
    required this.signingOut,
    required this.onSignOut,
  });

  final String userName;
  final String roleLabel;
  final bool signingOut;
  final VoidCallback onSignOut;

  static String displayNameFor(User user) {
    final name = user.username.trim();
    if (name.isNotEmpty) {
      return name;
    }
    final email = user.emailId.trim();
    if (email.contains('@')) {
      return email.split('@').first;
    }
    return email.isEmpty ? 'User' : email;
  }

  static String roleLabelFor(User user) {
    final role = user.primaryRole.trim().isNotEmpty
        ? user.primaryRole
        : (user.primaryMembership?.role ?? '');
    if (role.isEmpty) {
      return 'Organization member';
    }
    return role
        .replaceAll('_', ' ')
        .split(RegExp(r'\s+'))
        .map((part) => part.isEmpty ? '' : '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 720;
    final showProductSubtitle = width >= 560;

    return ClipRect(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF102849), Color(0xFF123D64), Color(0xFF092848)],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _HeaderWavePainter())),
            Positioned(
              right: compact ? 40 : 120,
              top: 0,
              bottom: 0,
              child: Opacity(
                opacity: 0.35,
                child: Icon(Icons.cloud_outlined, size: compact ? 72 : 100, color: Colors.white.withValues(alpha: 0.5)),
              ),
            ),
            SafeArea(
              bottom: false,
              child: SizedBox(
                height: compact ? 72 : 84,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 22),
                  child: Row(
                    children: [
                      Flexible(
                        flex: compact ? 0 : 2,
                        child: Image.asset(
                          'assets/logo.png',
                          height: compact ? 34 : 42,
                          fit: BoxFit.contain,
                          alignment: Alignment.centerLeft,
                        ),
                      ),
                      if (!compact) ...[
                        const SizedBox(width: 18),
                        Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.28)),
                        const SizedBox(width: 18),
                      ],
                      if (showProductSubtitle)
                        Flexible(
                          flex: 3,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ZenAiOps™',
                                overflow: TextOverflow.ellipsis,
                                style: portalText(
                                  size: compact ? 17 : 20,
                                  weight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.1,
                                ),
                              ),
                              if (!compact)
                                Text(
                                  'AI-POWERED AZURE MANAGED SERVICES DASHBOARD',
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: portalText(
                                    size: 9.5,
                                    weight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.82),
                                    letterSpacing: 0.6,
                                    height: 1.25,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      const Spacer(),
                      if (!compact)
                        _HeaderIconButton(
                          icon: Icons.notifications_outlined,
                          showBadge: true,
                          onPressed: () {},
                        ),
                      if (!compact) const SizedBox(width: 8),
                      Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.28)),
                      const SizedBox(width: 10),
                      _ProfileAndSignOut(
                        compact: compact,
                        userName: userName,
                        roleLabel: roleLabel,
                        signingOut: signingOut,
                        onSignOut: onSignOut,
                      ),
                    ],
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

class _ProfileAndSignOut extends StatelessWidget {
  const _ProfileAndSignOut({
    required this.compact,
    required this.userName,
    required this.roleLabel,
    required this.signingOut,
    required this.onSignOut,
  });

  final bool compact;
  final String userName;
  final String roleLabel;
  final bool signingOut;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final profile = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: compact ? 17 : 19,
          backgroundColor: const Color(0xFF1A7BBE),
          child: Icon(Icons.person_outline, color: Colors.white, size: compact ? 20 : 22),
        ),
        if (!compact) ...[
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  userName,
                  overflow: TextOverflow.ellipsis,
                  style: portalText(size: 14.5, weight: FontWeight.w700, color: Colors.white, height: 1.15),
                ),
                Text(
                  roleLabel,
                  overflow: TextOverflow.ellipsis,
                  style: portalText(size: 12, weight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.78)),
                ),
              ],
            ),
          ),
        ],
      ],
    );

    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          profile,
          const SizedBox(width: 8),
          _SignOutControl(compact: true, signingOut: signingOut, onSignOut: onSignOut),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        profile,
        const SizedBox(width: 14),
        _SignOutControl(compact: false, signingOut: signingOut, onSignOut: onSignOut),
      ],
    );
  }
}

class _SignOutControl extends StatelessWidget {
  const _SignOutControl({
    required this.compact,
    required this.signingOut,
    required this.onSignOut,
  });

  final bool compact;
  final bool signingOut;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: signingOut ? null : onSignOut,
      icon: signingOut
          ? SizedBox(
              width: compact ? 14 : 16,
              height: compact ? 14 : 16,
              child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : Icon(Icons.logout_rounded, size: compact ? 16 : 18, color: Colors.white.withValues(alpha: 0.95)),
      label: Text(
        'Sign out',
        style: portalText(
          size: compact ? 12.5 : 13.5,
          weight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.onPressed,
    this.showBadge = false,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon, color: Colors.white.withValues(alpha: 0.92), size: 24),
          if (showBadge)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(color: Color(0xFFE53935), shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeaderWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.06),
          Colors.white.withValues(alpha: 0.02),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    final path = Path();
    for (var i = 0; i < 5; i++) {
      final y = size.height * (0.35 + i * 0.12);
      path.moveTo(0, y);
      for (var x = 0.0; x <= size.width; x += 8) {
        path.lineTo(x, y + math.sin((x / size.width) * math.pi * 3 + i) * 6);
      }
    }
    canvas.drawPath(path, paint..strokeWidth = 1.2..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}