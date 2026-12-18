import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../portal/portal_content.dart';
import '../portal/portal_style.dart';
import '../services/auth_service.dart';
import '../services/auth_window.dart';
import '../services/enquiry_service.dart';
import 'sign_in_page.dart';
import 'sign_up_page.dart';

class ZensusPortal extends StatefulWidget {
  const ZensusPortal({super.key});

  @override
  State<ZensusPortal> createState() => _ZensusPortalState();
}

class _ZensusPortalState extends State<ZensusPortal> {
  final _scrollController = ScrollController();
  final _formKey = GlobalKey<FormState>();
  final _homeKey = GlobalKey();
  final _servicesKey = GlobalKey();
  final _plansKey = GlobalKey();
  final _compareKey = GlobalKey();
  final _approachKey = GlobalKey();
  final _contactKey = GlobalKey();
  final _nameController = TextEditingController();
  final _companyController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  final _enquiryService = EnquiryService();

  String _service = portalPlanOptions.first;
  bool _menuOpen = false;
  bool _submitting = false;
  final Set<String> _openingAuth = {};
  String? _formError;
  String? _formSuccess;

  @override
  void initState() {
    super.initState();
    AuthService().subscriptionNames();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    _companyController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null || !_scrollController.hasClients) {
      return;
    }
    final box = target.findRenderObject();
    if (box is! RenderBox) {
      return;
    }
    final dy = box.localToGlobal(Offset.zero).dy;
    final header = MediaQuery.sizeOf(context).width < 600 ? 66.0 : 84.0;
    final next = (_scrollController.offset + dy - header).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      next,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
    if (_menuOpen) {
      setState(() => _menuOpen = false);
    }
  }

  void _choosePlan(String plan) {
    setState(() => _service = plan);
    _scrollTo(_contactKey);
  }

  void _openRegister() {
    _openAuth(AuthWindow.register, const SignUpPage());
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _submitting = true;
      _formError = null;
      _formSuccess = null;
    });
    final result = await _enquiryService.submit(
      fullName: _nameController.text,
      company: _companyController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      serviceOfInterest: _service,
      message: _messageController.text,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _submitting = false;
      if (result.success) {
        _formSuccess = result.message;
        _messageController.clear();
      } else {
        _formError = result.message.isEmpty ? 'Unable to send the enquiry' : result.message;
      }
    });
  }

  void _openSignIn() {
    _openAuth(AuthWindow.signIn, const SignInPage());
  }

  Future<void> _openAuth(String route, Widget fallback) async {
    if (_menuOpen) {
      setState(() => _menuOpen = false);
    }
    if (!_openingAuth.add(route)) {
      return;
    }
    var openedSeparateWindow = false;
    try {
      openedSeparateWindow = await AuthWindow.open(route);
    } catch (_) {
      openedSeparateWindow = false;
    } finally {
      _openingAuth.remove(route);
    }
    if (openedSeparateWindow) {
      return;
    }
    if (!mounted) {
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => fallback),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
        data: Theme.of(context).copyWith(textTheme: GoogleFonts.interTextTheme()),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final compact = width < 600;
            final medium = width < 900;
            final showLinks = width >= 1040;
            return Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Hero(sectionKey: _homeKey, compact: compact, medium: medium, onConsult: () => _scrollTo(_contactKey), onPlans: () => _scrollTo(_plansKey)),
                        _Services(sectionKey: _servicesKey, width: width),
                        _Plans(sectionKey: _plansKey, width: width, onRegister: _openRegister),
                        _Compare(sectionKey: _compareKey, width: width),
                        _Approach(sectionKey: _approachKey, width: width),
                        _CallToAction(compact: compact, medium: medium, onAssess: () => _choosePlan('Azure Assessment')),
                        _Contact(
                          sectionKey: _contactKey,
                          formKey: _formKey,
                          compact: compact,
                          medium: medium,
                          nameController: _nameController,
                          companyController: _companyController,
                          emailController: _emailController,
                          phoneController: _phoneController,
                          messageController: _messageController,
                          service: _service,
                          submitting: _submitting,
                          error: _formError,
                          success: _formSuccess,
                          onServiceChanged: (value) => setState(() => _service = value),
                          onSubmit: _submit,
                        ),
                        _PortalFooter(
                          onServices: () => _scrollTo(_servicesKey),
                          onPlans: () => _scrollTo(_plansKey),
                          onContact: () => _scrollTo(_contactKey),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _Header(
                    compact: compact,
                    dense: width < 520,
                    showLinks: showLinks,
                    menuOpen: _menuOpen,
                    onMenu: () => setState(() => _menuOpen = !_menuOpen),
                    onHome: () => _scrollTo(_homeKey),
                    onServices: () => _scrollTo(_servicesKey),
                    onPlans: () => _scrollTo(_plansKey),
                    onCompare: () => _scrollTo(_compareKey),
                    onApproach: () => _scrollTo(_approachKey),
                    onSignIn: _openSignIn,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.compact,
    required this.dense,
    required this.showLinks,
    required this.menuOpen,
    required this.onMenu,
    required this.onHome,
    required this.onServices,
    required this.onPlans,
    required this.onCompare,
    required this.onApproach,
    required this.onSignIn,
  });

  final bool compact;
  final bool dense;
  final bool showLinks;
  final bool menuOpen;
  final VoidCallback onMenu;
  final VoidCallback onHome;
  final VoidCallback onServices;
  final VoidCallback onPlans;
  final VoidCallback onCompare;
  final VoidCallback onApproach;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xF0FFFFFF),
            border: Border(bottom: BorderSide(color: PortalColors.line)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Frame(
                child: SizedBox(
                  height: compact ? 66 : 76,
                  child: Row(
                    children: [
                      Flexible(child: _Brand(onTap: onHome, dense: dense)),
                      if (showLinks) ...[
                        _NavLink(label: 'Services', onTap: onServices),
                        _NavLink(label: 'Plans', onTap: onPlans),
                        _NavLink(label: 'Compare', onTap: onCompare),
                        _NavLink(label: 'Our approach', onTap: onApproach),
                        const SizedBox(width: 8),
                        _PortalButton(label: 'Sign in', onPressed: onSignIn),
                      ] else ...[
                        const SizedBox(width: 8),
                        _PortalButton(label: 'Sign in', compact: true, onPressed: onSignIn),
                      ],
                      if (!showLinks)
                        IconButton(
                          tooltip: menuOpen ? 'Close menu' : 'Open menu',
                          onPressed: onMenu,
                          icon: Icon(menuOpen ? Icons.close : Icons.menu, color: PortalColors.navy),
                        ),
                    ],
                  ),
                ),
              ),
              if (!showLinks && menuOpen)
                _Frame(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _NavLink(label: 'Services', onTap: onServices, block: true),
                        _NavLink(label: 'Plans', onTap: onPlans, block: true),
                        _NavLink(label: 'Compare', onTap: onCompare, block: true),
                        _NavLink(label: 'Our approach', onTap: onApproach, block: true),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.onTap, required this.dense});

  final VoidCallback onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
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
                  style: portalText(size: dense ? 16 : 19.5, weight: FontWeight.w800, color: PortalColors.navy, height: 1.1, letterSpacing: -0.4),
                ),
                if (!dense)
                  Text(
                    'CLOUD • SECURITY • FINOPS',
                    overflow: TextOverflow.ellipsis,
                    style: portalText(size: 9.5, weight: FontWeight.w700, color: PortalColors.muted, height: 1.2, letterSpacing: 1.2),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onTap, this.block = false});

  final String label;
  final VoidCallback onTap;
  final bool block;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: block ? 0 : 18),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: PortalColors.navLink,
          padding: EdgeInsets.symmetric(horizontal: block ? 0 : 6, vertical: block ? 10 : 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: block ? Alignment.centerLeft : Alignment.center,
        ),
        child: Text(label, style: portalText(size: 14.4, color: PortalColors.navLink, height: 1.2)),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.sectionKey,
    required this.compact,
    required this.medium,
    required this.onConsult,
    required this.onPlans,
  });

  final GlobalKey sectionKey;
  final bool compact;
  final bool medium;
  final VoidCallback onConsult;
  final VoidCallback onPlans;

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: PortalColors.eyebrowBg,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: PortalColors.eyebrowLine),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFF2D8CF0), shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(
                'AZURE MANAGED CLOUD SERVICES',
                style: portalText(size: 12, weight: FontWeight.w800, color: PortalColors.eyebrow, letterSpacing: 0.7, height: 1.2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              style: portalText(
                size: compact ? 42 : (medium ? 56 : 68),
                weight: FontWeight.w800,
                color: PortalColors.navy,
                height: 1.06,
                letterSpacing: -1.6,
              ),
              children: const [
                TextSpan(text: 'Your cloud.\n'),
                TextSpan(text: 'Managed. Optimized.\n', style: TextStyle(color: PortalColors.blue)),
                TextSpan(text: 'Secured.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 590),
          child: Text(
            'Keep your Microsoft Azure environment reliable, cost-conscious and secure. ZensusTech helps you move from reactive troubleshooting to structured cloud operations.',
            style: portalText(size: compact ? 16 : 18, color: PortalColors.muted, height: 1.6),
          ),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _PortalButton(label: 'Book a free consultation  →', onPressed: onConsult),
            _PortalButton(label: 'Explore service plans', kind: _ButtonKind.outline, onPressed: onPlans),
          ],
        ),
        const SizedBox(height: 30),
        const Wrap(
          spacing: 22,
          runSpacing: 10,
          children: [
            _TrustItem('Proactive cloud operations'),
            _TrustItem('Cost visibility'),
            _TrustItem('Security-focused support'),
          ],
        ),
      ],
    );

    final art = _HeroArt(compact: compact, medium: medium);
    return Container(
      key: sectionKey,
      padding: EdgeInsets.fromLTRB(0, compact ? 116 : 140, 0, compact ? 50 : 68),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-0.8, -1),
          end: Alignment(1, 0.6),
          colors: [PortalColors.heroStart, Colors.white, PortalColors.heroEnd],
          stops: [0, 0.54, 1],
        ),
      ),
      child: _Frame(
        child: medium
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [copy, const SizedBox(height: 34), art],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 102, child: copy),
                  const SizedBox(width: 48),
                  Expanded(flex: 98, child: art),
                ],
              ),
      ),
    );
  }
}

class _TrustItem extends StatelessWidget {
  const _TrustItem(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('✓', style: portalText(size: 14, weight: FontWeight.w900, color: PortalColors.green)),
        const SizedBox(width: 7),
        Text(label, style: portalText(size: 13.3, color: PortalColors.trust)),
      ],
    );
  }
}

class _HeroArt extends StatelessWidget {
  const _HeroArt({required this.compact, required this.medium});

  final bool compact;
  final bool medium;

  @override
  Widget build(BuildContext context) {
    final height = compact ? 290.0 : (medium ? 370.0 : 450.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: SizedBox(
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/portal/hero.jpg',
                  fit: BoxFit.cover,
                  semanticLabel: 'Blue digital globe representing global cloud infrastructure',
                ),
              ),
            ),
            Positioned(
              top: compact ? 10 : 22,
              right: compact ? 8 : 12,
              child: _FloatCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('24×7', style: portalText(size: 20, weight: FontWeight.w800, color: PortalColors.blue, height: 1.2)),
                    Text('Gold plan coverage', style: portalText(size: 12, color: PortalColors.muted, height: 1.3)),
                  ],
                ),
              ),
            ),
            Positioned(
              left: compact ? 8 : 12,
              bottom: compact ? 12 : 25,
              child: _FloatCard(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 210),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cloud operations with clarity', style: portalText(size: 15, weight: FontWeight.w800, color: PortalColors.navy, height: 1.3)),
                      Text('Monitor • Manage • Optimize', style: portalText(size: 12, color: PortalColors.muted)),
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

class _FloatCard extends StatelessWidget {
  const _FloatCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PortalColors.line),
        boxShadow: const [BoxShadow(color: Color(0x140B2A4C), blurRadius: 24, offset: Offset(0, 10))],
      ),
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13), child: child),
    );
  }
}

class _Services extends StatelessWidget {
  const _Services({required this.sectionKey, required this.width});

  final GlobalKey sectionKey;
  final double width;

  @override
  Widget build(BuildContext context) {
    final columns = width < 600 ? 1 : (width < 900 ? 2 : 3);
    return Container(
      key: sectionKey,
      padding: EdgeInsets.symmetric(vertical: width < 600 ? 58 : 82),
      color: Colors.white,
      child: _Frame(
        child: Column(
          children: [
            const _SectionHead(
              kicker: 'What we do',
              title: 'One partner for your Azure operations',
              body: 'Practical managed services that help your team improve visibility, control costs and strengthen operational resilience.',
            ),
            _FillGrid(
              columns: columns,
              gap: 20,
              count: portalServices.length,
              itemBuilder: (index, fill) => _ServiceCard(service: portalServices[index], fillHeight: fill),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.fillHeight});

  final PortalService service;
  final bool fillHeight;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PortalColors.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          mainAxisSize: fillHeight ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 180,
              child: Image.asset(service.image, fit: BoxFit.cover, semanticLabel: service.imageLabel),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.translate(
                    offset: const Offset(0, -22),
                    child: Container(
                      width: 43,
                      height: 43,
                      decoration: BoxDecoration(
                        color: PortalColors.pale,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: Icon(service.icon, size: 20, color: PortalColors.blue),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(service.title, style: portalText(size: 18, weight: FontWeight.w800, color: PortalColors.navy, height: 1.25)),
                        const SizedBox(height: 7),
                        Text(service.body, style: portalText(size: 14.5, color: PortalColors.muted, height: 1.55)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Plans extends StatelessWidget {
  const _Plans({required this.sectionKey, required this.width, required this.onRegister});

  final GlobalKey sectionKey;
  final double width;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final columns = width < 600 ? 1 : (width < 900 ? 2 : 3);
    return Container(
      key: sectionKey,
      color: PortalColors.bg,
      padding: EdgeInsets.symmetric(vertical: width < 600 ? 58 : 82),
      child: _Frame(
        child: Column(
          children: [
            const _SectionHead(
              kicker: 'Flexible service tiers',
              title: 'Choose the support that fits your business',
              body: 'Start with essential monitoring or choose a more proactive service for critical workloads. Pricing is tailored to your Azure environment and agreed scope.',
            ),
            _FillGrid(
              columns: columns,
              gap: 20,
              count: portalPlans.length,
              itemBuilder: (index, fill) {
                final plan = portalPlans[index];
                return _PlanCard(plan: plan, fillHeight: fill, onRegister: onRegister);
              },
            ),
            const SizedBox(height: 14),
            Text(
              'Coverage hours, response targets, remediation permissions and service exclusions are finalized in the customer-specific SLA and service agreement. Azure consumption and third-party licensing are separate unless stated otherwise.',
              style: portalText(size: 12.8, color: PortalColors.muted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.fillHeight, required this.onRegister});

  final PortalPlan plan;
  final bool fillHeight;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(27),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: plan.featured ? PortalColors.bright : PortalColors.line, width: plan.featured ? 2 : 1),
            boxShadow: plan.featured
                ? const [BoxShadow(color: Color(0x181264B0), blurRadius: 32, offset: Offset(0, 12))]
                : null,
          ),
          child: Column(
            mainAxisSize: fillHeight ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(color: plan.iconBackground, borderRadius: BorderRadius.circular(13)),
                  child: Icon(plan.icon, color: plan.iconColor, size: 24),
                ),
              ),
              const SizedBox(height: 16),
              Text(plan.name, style: portalText(size: 23, weight: FontWeight.w800, color: PortalColors.navy, height: 1.15)),
              const SizedBox(height: 2),
              Text(plan.tagline.toUpperCase(), style: portalText(size: 12.8, weight: FontWeight.w800, color: PortalColors.muted, letterSpacing: 1, height: 1.3)),
              const SizedBox(height: 10),
              Text(plan.summary, style: portalText(size: 14.7, color: PortalColors.muted, height: 1.5)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                decoration: BoxDecoration(color: PortalColors.coverage, borderRadius: BorderRadius.circular(10)),
                child: Text('◷  ${plan.coverage}', style: portalText(size: 13.4, weight: FontWeight.w700, color: PortalColors.heading, height: 1.35)),
              ),
              const SizedBox(height: 8),
              for (final feature in plan.features)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFEEF2F6)))),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('✓', style: portalText(size: 14, weight: FontWeight.w900, color: PortalColors.greenDeep, height: 1.35)),
                      const SizedBox(width: 9),
                      Expanded(child: Text(feature, style: portalText(size: 14, color: PortalColors.body, height: 1.4))),
                    ],
                  ),
                ),
              if (fillHeight) const Spacer(),
              const SizedBox(height: 24),
              _PortalButton(
                label: 'Register',
                kind: plan.featured ? _ButtonKind.primary : _ButtonKind.outline,
                expand: true,
                onPressed: onRegister,
              ),
            ],
          ),
        ),
        if (plan.featured)
          Positioned(
            top: -13,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(color: PortalColors.blue, borderRadius: BorderRadius.circular(100)),
              child: Text('POPULAR CHOICE', style: portalText(size: 11, weight: FontWeight.w800, color: Colors.white, letterSpacing: 0.5, height: 1.2)),
            ),
          ),
      ],
    );
  }
}

class _Compare extends StatelessWidget {
  const _Compare({required this.sectionKey, required this.width});

  final GlobalKey sectionKey;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: sectionKey,
      color: Colors.white,
      padding: EdgeInsets.symmetric(vertical: width < 600 ? 58 : 82),
      child: _Frame(
        child: Column(
          children: [
            const _SectionHead(
              kicker: 'At a glance',
              title: 'Compare the service levels',
              body: 'A summary of how support evolves from monitoring to managed operations and proactive optimization.',
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final tableWidth = math.max(740.0, constraints.maxWidth);
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: PortalColors.line),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: tableWidth,
                        child: Table(
                          columnWidths: const {
                            0: FlexColumnWidth(1.35),
                            1: FlexColumnWidth(1),
                            2: FlexColumnWidth(1),
                            3: FlexColumnWidth(1.25),
                          },
                          children: [
                            TableRow(
                              decoration: const BoxDecoration(color: PortalColors.tableHead),
                              children: [
                                _tableCell('Service area', header: true),
                                _tableCell('Bronze · Monitor', header: true),
                                _tableCell('Silver · Manage', header: true),
                                _tableCell('Gold · Optimize & Secure', header: true),
                              ],
                            ),
                            for (final row in portalComparison)
                              TableRow(
                                children: [
                                  _tableCell(row.area, strong: true),
                                  _tableCell(row.bronze),
                                  _tableCell(row.silver),
                                  _tableCell(row.gold),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Text(
              'Final contractual inclusions and SLA response times are confirmed in the service agreement.',
              style: portalText(size: 12.8, color: PortalColors.muted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tableCell(String value, {bool header = false, bool strong = false}) {
    final included = value.startsWith('✓');
    final missing = value == '—';
    final emphasis = value == '24×7';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: PortalColors.tableLine))),
      child: Text(
        value,
        style: portalText(
          size: header ? 14 : 14.1,
          weight: header || strong || included || emphasis ? FontWeight.w800 : FontWeight.w500,
          color: header
              ? PortalColors.navy
              : included
                  ? PortalColors.green
                  : missing
                      ? PortalColors.unavailable
                      : emphasis
                          ? PortalColors.navy
                          : PortalColors.body,
          height: 1.35,
        ),
      ),
    );
  }
}

class _Approach extends StatelessWidget {
  const _Approach({required this.sectionKey, required this.width});

  final GlobalKey sectionKey;
  final double width;

  @override
  Widget build(BuildContext context) {
    final columns = width < 600 ? 1 : (width < 900 ? 2 : 4);
    return Container(
      key: sectionKey,
      color: PortalColors.bg,
      padding: EdgeInsets.symmetric(vertical: width < 600 ? 58 : 82),
      child: _Frame(
        child: Column(
          children: [
            const _SectionHead(
              kicker: 'How we work',
              title: 'A clear path to better cloud operations',
              body: 'A practical onboarding approach that builds visibility first, then improves control and operational maturity.',
            ),
            _FillGrid(
              columns: columns,
              gap: 18,
              count: portalSteps.length,
              itemBuilder: (index, fill) => _StepCard(step: portalSteps[index], fillHeight: fill),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.step, required this.fillHeight});

  final PortalStep step;
  final bool fillHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PortalColors.line),
      ),
      child: Column(
        mainAxisSize: fillHeight ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: PortalColors.pale, borderRadius: BorderRadius.circular(12)),
            child: Text(step.number, style: portalText(size: 14, weight: FontWeight.w900, color: PortalColors.blue, height: 1)),
          ),
          const SizedBox(height: 15),
          Text(step.title, style: portalText(size: 16.8, weight: FontWeight.w800, color: PortalColors.navy, height: 1.25)),
          const SizedBox(height: 7),
          Text(step.body, style: portalText(size: 14.4, color: PortalColors.muted, height: 1.5)),
        ],
      ),
    );
  }
}

class _CallToAction extends StatelessWidget {
  const _CallToAction({required this.compact, required this.medium, required this.onAssess});

  final bool compact;
  final bool medium;
  final VoidCallback onAssess;

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('LET\'S TALK CLOUD', style: portalText(size: 12, weight: FontWeight.w800, color: PortalColors.ctaKicker, letterSpacing: 1.8)),
        const SizedBox(height: 8),
        Text(
          'Make your Azure environment work smarter.',
          style: portalText(size: compact ? 32 : 40, weight: FontWeight.w800, color: Colors.white, height: 1.15, letterSpacing: -0.8),
        ),
        const SizedBox(height: 12),
        Text(
          'Tell us about your environment and goals. We\'ll help you identify a managed service level that fits your business, workloads and operational needs.',
          style: portalText(size: 16, color: PortalColors.ctaText, height: 1.6),
        ),
        const SizedBox(height: 22),
        _PortalButton(label: 'Request an Azure assessment  →', kind: _ButtonKind.light, onPressed: onAssess),
      ],
    );
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 28 : 82),
      child: _Frame(
        child: Container(
          padding: EdgeInsets.all(compact ? 28 : 48),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment(-0.7, -1),
              end: Alignment(1, 1),
              colors: [PortalColors.navy, PortalColors.ctaEnd],
            ),
          ),
          child: medium
              ? copy
              : Row(
                  children: [
                    Expanded(flex: 12, child: copy),
                    const SizedBox(width: 35),
                    Expanded(
                      flex: 8,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/portal/cta.jpg',
                          height: 220,
                          fit: BoxFit.cover,
                          semanticLabel: 'Team collaborating on digital business operations',
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Contact extends StatelessWidget {
  const _Contact({
    required this.sectionKey,
    required this.formKey,
    required this.compact,
    required this.medium,
    required this.nameController,
    required this.companyController,
    required this.emailController,
    required this.phoneController,
    required this.messageController,
    required this.service,
    required this.submitting,
    required this.error,
    required this.success,
    required this.onServiceChanged,
    required this.onSubmit,
  });

  final GlobalKey sectionKey;
  final GlobalKey<FormState> formKey;
  final bool compact;
  final bool medium;
  final TextEditingController nameController;
  final TextEditingController companyController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController messageController;
  final String service;
  final bool submitting;
  final String? error;
  final String? success;
  final ValueChanged<String> onServiceChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('GET IN TOUCH', style: portalText(size: 12, weight: FontWeight.w800, color: PortalColors.blue, letterSpacing: 1.8)),
        const SizedBox(height: 10),
        Text(
          'Let\'s discuss your Azure needs.',
          style: portalText(size: compact ? 32 : 40, weight: FontWeight.w800, color: PortalColors.navy, height: 1.15, letterSpacing: -0.8),
        ),
        const SizedBox(height: 12),
        Text(
          'Share a few details and the ZensusTech team will follow up on the service level that fits your environment.',
          style: portalText(size: 16, color: PortalColors.muted, height: 1.6),
        ),
        const SizedBox(height: 8),
        for (final point in portalContactPoints)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('✓', style: portalText(size: 16, weight: FontWeight.w900, color: PortalColors.blue)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(point.$1, style: portalText(size: 15, weight: FontWeight.w800, color: PortalColors.heading, height: 1.3)),
                      Text(point.$2, style: portalText(size: 13, color: PortalColors.muted, height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    final form = Container(
      padding: const EdgeInsets.all(27),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PortalColors.line),
        boxShadow: const [BoxShadow(color: Color(0x080B2A4C), blurRadius: 28, offset: Offset(0, 10))],
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FormRow(
              stacked: compact,
              children: [
                _Field(
                  label: 'Full name *',
                  child: TextFormField(
                    controller: nameController,
                    enabled: !submitting,
                    textInputAction: TextInputAction.next,
                    decoration: _fieldDecoration('Your name'),
                    validator: (value) => value == null || value.trim().isEmpty ? 'Full name is required' : null,
                  ),
                ),
                _Field(
                  label: 'Company',
                  child: TextFormField(
                    controller: companyController,
                    enabled: !submitting,
                    textInputAction: TextInputAction.next,
                    decoration: _fieldDecoration('Company name'),
                  ),
                ),
              ],
            ),
            _FormRow(
              stacked: compact,
              children: [
                _Field(
                  label: 'Business email *',
                  child: TextFormField(
                    controller: emailController,
                    enabled: !submitting,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: _fieldDecoration('you@company.com'),
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (email.isEmpty) {
                        return 'Business email is required';
                      }
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                        return 'Enter a valid business email';
                      }
                      return null;
                    },
                  ),
                ),
                _Field(
                  label: 'Phone',
                  child: TextFormField(
                    controller: phoneController,
                    enabled: !submitting,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: _fieldDecoration('+91 ...'),
                    validator: (value) {
                      final phone = value?.trim() ?? '';
                      if (phone.isEmpty) {
                        return null;
                      }
                      if (phone.length > 30 || !RegExp(r'^[0-9+()\-\s.]+$').hasMatch(phone)) {
                        return 'Enter a valid phone number';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            _Field(
              label: 'Service of interest',
              child: DropdownButtonFormField<String>(
                key: ValueKey(service),
                initialValue: service,
                items: [
                  for (final option in portalPlanOptions)
                    DropdownMenuItem(value: option, child: Text(option, style: portalText(size: 14.5))),
                ],
                onChanged: submitting ? null : (value) {
                  if (value != null) {
                    onServiceChanged(value);
                  }
                },
                decoration: _fieldDecoration(''),
              ),
            ),
            _Field(
              label: 'What would you like help with?',
              child: TextFormField(
                controller: messageController,
                enabled: !submitting,
                minLines: 4,
                maxLines: 6,
                maxLength: 2000,
                decoration: _fieldDecoration('Tell us about your Azure environment or current challenges...'),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: _PortalButton(
                label: submitting ? 'Sending' : 'Send enquiry',
                onPressed: submitting ? null : onSubmit,
              ),
            ),
            if (success != null) ...[
              const SizedBox(height: 10),
              Text(success!, style: portalText(size: 13, weight: FontWeight.w700, color: PortalColors.green, height: 1.4)),
            ],
            if (error != null) ...[
              const SizedBox(height: 10),
              Text(error!, style: portalText(size: 13, weight: FontWeight.w700, color: const Color(0xFFBA1A1A), height: 1.4)),
            ],
            const SizedBox(height: 10),
            Text(
              'We use these details only to respond to your enquiry.',
              style: portalText(size: 12.8, color: PortalColors.muted, height: 1.45),
            ),
          ],
        ),
      ),
    );

    return Container(
      key: sectionKey,
      color: Colors.white,
      padding: EdgeInsets.only(top: compact ? 20 : 8, bottom: compact ? 58 : 82),
      child: _Frame(
        child: medium
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [info, const SizedBox(height: 28), form])
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 9, child: info),
                  const SizedBox(width: 35),
                  Expanded(flex: 11, child: form),
                ],
              ),
      ),
    );
  }
}

class _PortalFooter extends StatelessWidget {
  const _PortalFooter({required this.onServices, this.onPlans, this.onContact});

  final VoidCallback? onServices;
  final VoidCallback? onPlans;
  final VoidCallback? onContact;

  @override
  Widget build(BuildContext context) {
    if (onServices == null) {
      return const SizedBox.shrink();
    }
    final year = DateTime.now().year;
    return ColoredBox(
      color: PortalColors.footer,
      child: _Frame(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 20,
            runSpacing: 16,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ZensusTech', style: portalText(size: 16, weight: FontWeight.w800, color: Colors.white)),
                  Text('Cloud services that help your business move forward.', style: portalText(size: 12.8, color: PortalColors.footerMuted)),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _FooterLink('Services', onServices!),
                  _FooterLink('Plans', onPlans!),
                  _FooterLink('Contact', onContact!),
                ],
              ),
              Text('© $year ZensusTech. All rights reserved.', style: portalText(size: 12.8, color: PortalColors.footerMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Text(label, style: portalText(size: 13.6, color: PortalColors.footerText)),
    );
  }
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.kicker, required this.title, required this.body});

  final String kicker;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 42),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 730),
        child: Column(
          children: [
            Text(kicker.toUpperCase(), style: portalText(size: 12, weight: FontWeight.w800, color: PortalColors.blue, letterSpacing: 1.8)),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: portalText(
                size: MediaQuery.sizeOf(context).width < 600 ? 32 : 40,
                weight: FontWeight.w800,
                color: PortalColors.navy,
                height: 1.15,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 14),
            Text(body, textAlign: TextAlign.center, style: portalText(size: 16.3, color: PortalColors.muted, height: 1.6)),
          ],
        ),
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(16.0, constraints.maxWidth * 0.04);
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: Center(
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1160), child: child),
          ),
        );
      },
    );
  }
}

class _FillGrid extends StatelessWidget {
  const _FillGrid({
    required this.columns,
    required this.gap,
    required this.count,
    required this.itemBuilder,
  });

  final int columns;
  final double gap;
  final int count;
  final Widget Function(int index, bool fillHeight) itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (columns <= 1) {
      return Column(
        children: [
          for (var index = 0; index < count; index++) ...[
            if (index > 0) SizedBox(height: gap),
            itemBuilder(index, false),
          ],
        ],
      );
    }
    final rows = <Widget>[];
    var index = 0;
    while (index < count) {
      final remaining = count - index;
      final take = math.min(columns, remaining);
      final children = <Widget>[];
      for (var column = 0; column < take; column++) {
        if (column > 0) {
          children.add(SizedBox(width: gap));
        }
        children.add(Expanded(child: itemBuilder(index, false)));
        index++;
      }
      rows.add(Row(crossAxisAlignment: CrossAxisAlignment.start, children: children));
    }
    return Column(
      children: [
        for (var row = 0; row < rows.length; row++) ...[
          if (row > 0) SizedBox(height: gap),
          rows[row],
        ],
      ],
    );
  }
}

class _FormRow extends StatelessWidget {
  const _FormRow({required this.children, required this.stacked});

  final List<Widget> children;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    if (stacked) {
      return Column(children: children);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < children.length; index++) ...[
          if (index > 0) const SizedBox(width: 14),
          Expanded(child: children[index]),
        ],
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: portalText(size: 13, weight: FontWeight.w700, color: PortalColors.heading, height: 1.2)),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

InputDecoration _fieldDecoration(String hint) {
  const border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(9)),
    borderSide: BorderSide(color: PortalColors.fieldBorder),
  );
  return InputDecoration(
    hintText: hint.isEmpty ? null : hint,
    hintStyle: portalText(size: 14.5, color: PortalColors.unavailable),
    filled: true,
    fillColor: Colors.white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: border,
    enabledBorder: border,
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(9)),
      borderSide: BorderSide(color: PortalColors.blue, width: 1.4),
    ),
    errorBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(9)),
      borderSide: BorderSide(color: Color(0xFFBA1A1A)),
    ),
    focusedErrorBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(9)),
      borderSide: BorderSide(color: Color(0xFFBA1A1A)),
    ),
    errorStyle: portalText(size: 12, color: const Color(0xFFBA1A1A), height: 1.3),
  );
}

enum _ButtonKind { primary, outline, light }

class _PortalButton extends StatefulWidget {
  const _PortalButton({
    required this.label,
    required this.onPressed,
    this.kind = _ButtonKind.primary,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final _ButtonKind kind;
  final bool expand;
  final bool compact;

  @override
  State<_PortalButton> createState() => _PortalButtonState();
}

class _PortalButtonState extends State<_PortalButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    late Color background;
    late Color foreground;
    late Color border;
    switch (widget.kind) {
      case _ButtonKind.primary:
        background = _hover && enabled ? PortalColors.blueDark : PortalColors.blue;
        foreground = Colors.white;
        border = Colors.transparent;
      case _ButtonKind.outline:
        background = Colors.white;
        foreground = _hover && enabled ? PortalColors.blue : PortalColors.navy;
        border = _hover && enabled ? PortalColors.blue : PortalColors.outlineBorder;
      case _ButtonKind.light:
        background = Colors.white;
        foreground = PortalColors.lightButton;
        border = Colors.transparent;
    }
    final button = MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Opacity(
        opacity: enabled ? 1 : 0.65,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border),
            boxShadow: widget.kind == _ButtonKind.primary
                ? const [BoxShadow(color: Color(0x261264B0), blurRadius: 16, offset: Offset(0, 8))]
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: widget.onPressed,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: widget.compact ? 12 : 18, vertical: widget.compact ? 10 : 12),
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: portalText(
                    size: widget.compact ? 12.8 : 14.7,
                    weight: FontWeight.w700,
                    color: foreground,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (!widget.expand) {
      return button;
    }
    return SizedBox(width: double.infinity, child: button);
  }
}
