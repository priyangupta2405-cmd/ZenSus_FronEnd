import 'package:flutter/material.dart';

import '../theme/zensus_theme.dart';

class ZensusFrame extends StatelessWidget {
  const ZensusFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZensusColors.heroEnd,
      body: Column(
        children: [
          const _LogoBar(),
          Expanded(
            child: DecoratedBox(
              decoration: const BoxDecoration(gradient: ZensusColors.heroGradient),
              child: Stack(
                children: [
                  const Positioned.fill(child: CustomPaint(painter: _GridPainter())),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final card = _FormCard(child: child);
                      if (constraints.maxWidth < 960) {
                        return card;
                      }
                      return Row(
                        children: [
                          const Expanded(child: _HeroCopy()),
                          Expanded(child: card),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoBar extends StatelessWidget {
  const _LogoBar();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 76,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: ZensusColors.border)),
          ),
          child: Row(
            children: [
              if (Navigator.of(context).canPop())
                IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back, color: ZensusColors.foreground),
                )
              else
                const SizedBox(width: 12),
              Image.asset(
                'assets/logo.png',
                height: 48,
                fit: BoxFit.contain,
                alignment: Alignment.centerLeft,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final minHeight = constraints.maxHeight - 96;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(48),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight > 0 ? minHeight : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
          Text(
            'INTELLIGENT CLOUD OPERATIONS',
            style: textTheme.labelLarge?.copyWith(
              color: ZensusColors.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Stronger Security. Smarter Operations.',
            style: textTheme.headlineMedium?.copyWith(
              color: ZensusColors.heroText,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Continuous visibility across cloud security, operations, compliance and cost.',
            style: textTheme.titleMedium?.copyWith(
              color: ZensusColors.heroText.withValues(alpha: 0.82),
              height: 1.4,
            ),
          ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Material(
            color: Colors.white,
            elevation: 10,
            shadowColor: const Color(0x66040D22),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x14F8FAFD)
      ..strokeWidth = 1;
    const step = 48.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
