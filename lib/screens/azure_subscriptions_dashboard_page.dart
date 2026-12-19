import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user.dart';
import '../portal/portal_style.dart';
import '../widgets/zenaiops_app_header.dart';
import 'zenaiops_identity_dashboard_widgets.dart';

const _navy = Color(0xFF0B1E46);
const _blue = Color(0xFF2563EB);
const _borderColor = Color(0xFFDCE5EF);
const _ink = Color(0xFF132E50);
const _muted = Color(0xFF607086);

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

Map<String, dynamic>? parseGraphOrganization(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      final value = decoded['value'];
      if (value is List && value.isNotEmpty && value.first is Map) {
        return Map<String, dynamic>.from(value.first as Map);
      }
      return decoded;
    }
    if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
      return Map<String, dynamic>.from(decoded.first as Map);
    }
  } catch (_) {}
  return null;
}

String graphOrganizationString(
  Map<String, dynamic> organization,
  String key, {
  String fallback = 'Not available',
}) {
  final value = organization[key];
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

String _text(Map<String, dynamic>? data, String key, String fallback) {
  final value = data?[key]?.toString().trim();
  return value == null || value.isEmpty ? fallback : value;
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

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(textTheme: GoogleFonts.interTextTheme()),
      child: _ResponsiveDashboardShell(
        user: user,
        resultJson: resultJson,
        signingOut: signingOut,
        onSignOut: onSignOut ?? () {},
      ),
    );
  }
}

class AzureSubscriptionsDashboardBody extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return AzureSubscriptionsDashboardPage(
      user: user,
      resultJson: resultJson,
      statusMessage: statusMessage,
      signingOut: signingOut,
      onSignOut: onSignOut,
    );
  }
}

class _ResponsiveDashboardShell extends StatefulWidget {
  const _ResponsiveDashboardShell({
    required this.user,
    required this.resultJson,
    required this.signingOut,
    required this.onSignOut,
  });

  final User user;
  final String resultJson;
  final bool signingOut;
  final VoidCallback onSignOut;

  @override
  State<_ResponsiveDashboardShell> createState() =>
      _ResponsiveDashboardShellState();
}

class _ResponsiveDashboardShellState extends State<_ResponsiveDashboardShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  String _activeMenu = 'Dashboard';

  static const _menuItems = <({IconData icon, String label})>[
    (icon: Icons.grid_view_rounded, label: 'Dashboard'),
    (icon: Icons.shield_outlined, label: 'Security'),
    (icon: Icons.pie_chart_outline_rounded, label: 'Cost / FinOps'),
    (icon: Icons.settings_suggest_outlined, label: 'Operations'),
    (icon: Icons.people_outline_rounded, label: 'Identity & Access'),
    (icon: Icons.rule_outlined, label: 'Compliance'),
    (icon: Icons.description_outlined, label: 'Reports'),
    (icon: Icons.settings_outlined, label: 'Settings'),
  ];

  Widget _navigation({bool compact = false}) {
    return Container(
      width: compact ? 74 : 220,
      color: _navy,
      child: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 14),
          children: [
            for (final item in _menuItems)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 10 : 12,
                  vertical: 3,
                ),
                child: Material(
                  color: _activeMenu == item.label ? _blue : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  child: InkWell(
                    onTap: () {
                      setState(() => _activeMenu = item.label);
                      if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
                        Navigator.pop(context);
                      }
                    },
                    borderRadius: BorderRadius.circular(9),
                    child: Tooltip(
                      message: compact ? item.label : '',
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 10 : 12,
                          vertical: 11,
                        ),
                        child: compact
                            ? Icon(item.icon, size: 19, color: Colors.white)
                            : Row(
                                children: [
                                  Icon(item.icon,
                                      size: 19, color: Colors.white),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(
                                      item.label,
                                      overflow: TextOverflow.ellipsis,
                                      style: portalText(
                                        size: 12.5,
                                        weight: _activeMenu == item.label
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: Colors.white,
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
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < 600;
    final tablet = width >= 600 && width <= 1024;
    final organization = parseGraphOrganization(widget.resultJson);
    final tenantId = _text(organization, 'id', '—');

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF7FAFF),
      drawer: mobile ? Drawer(child: _navigation()) : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZenAiOpsAppHeader(
            userName: ZenAiOpsAppHeader.displayNameFor(widget.user),
            roleLabel: ZenAiOpsAppHeader.roleLabelFor(widget.user),
            signingOut: widget.signingOut,
            onSignOut: widget.onSignOut,
            onMenuPressed:
                mobile ? () => _scaffoldKey.currentState?.openDrawer() : null,
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!mobile && !tablet) _navigation(),
                if (tablet) _navigation(compact: true),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(mobile ? 14 : 22),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1440),
                        child: SizedBox(
                          width: double.infinity,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TenantHeaderBar(
                                organization: organization,
                                tenantId: tenantId,
                                activeMenu: _activeMenu,
                                onSignOut: widget.onSignOut,
                              ),
                              const SizedBox(height: 18),
                              if (_activeMenu == 'Identity & Access')
                                SizedBox(
                                  height: MediaQuery.sizeOf(context).height - 240,
                                  child: const ZenAiOpsIdentityAccessContent(),
                                
  )
                              else if (_activeMenu == 'Cost / FinOps')
                                const KpiMetricsGrid()
                              else
                                _MenuPlaceholder(title: _activeMenu),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TenantHeaderBar extends StatefulWidget {
  const TenantHeaderBar({
    super.key,
    required this.organization,
    required this.tenantId,
    required this.activeMenu,
    required this.onSignOut,
  });

  final Map<String, dynamic>? organization;
  final String tenantId;
  final String activeMenu;
  final VoidCallback onSignOut;

  @override
  State<TenantHeaderBar> createState() => _TenantHeaderBarState();
}

class _TenantHeaderBarState extends State<TenantHeaderBar> {
  String _scope = 'Tenant';
  String? _selectedSubscription;
  DateTime _lastUpdated = DateTime.now();

  String _formatLastUpdated(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hour12:$min $period';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < 600;
    final tenantName =
        _text(widget.organization, 'displayName', 'Microsoft Azure tenant');
    final region = _text(widget.organization, 'countryLetterCode', 'IN');
    final city = _text(widget.organization, 'city', 'Location not available')
        .replaceAll(RegExp(r',\s*$'), '');
    final domains = widget.organization?['verifiedDomains'] is List
        ? (widget.organization!['verifiedDomains'] as List)
            .whereType()
            .map((item) => item['name']?.toString() ?? '')
            .where((item) => item.isNotEmpty)
            .toList()
        : <String>[];
    final primaryDomain =
        domains.isEmpty ? 'No verified domain' : domains.first;

    final sectionLabelStyle = portalText(
      size: 9.5,
      weight: FontWeight.w700,
      color: _muted,
      letterSpacing: 0.6,
    );

    final vDivider = Container(
      width: 1,
      height: 54,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      color: const Color(0xFFE5EBF2),
    );

    const rightBlockWidth = 436.0;

    final identity = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: mobile ? 42 : 46,
          height: mobile ? 42 : 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _blue,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            tenantName.isNotEmpty
                ? tenantName.substring(0, 1).toUpperCase()
                : 'T',
            style: portalText(
              size: mobile ? 20 : 22,
              weight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        if (!mobile) vDivider else const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('CURRENT TENANT', style: sectionLabelStyle),
              const SizedBox(height: 2),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      tenantName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: portalText(
                        size: mobile ? 14 : 15.5,
                        weight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E8),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      region,
                      style: portalText(
                        size: 10,
                        weight: FontWeight.w700,
                        color: const Color(0xFFC96A20),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Wrap(
                spacing: 8,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    primaryDomain,
                    overflow: TextOverflow.ellipsis,
                    style: portalText(size: 11.5, color: _muted),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: _muted,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        city,
                        overflow: TextOverflow.ellipsis,
                        style: portalText(size: 11.5, color: _muted),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    final scopeControl = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('SCOPE', style: sectionLabelStyle),
        const SizedBox(height: 4),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
              value: 'Tenant',
              icon: Icon(Icons.cloud_outlined, size: 15),
              label: Text('Tenant'),
            ),
            ButtonSegment(
              value: 'Subscription',
              icon: Icon(Icons.description_outlined, size: 15),
              label: Text('Subscription'),
            ),
          ],
          selected: {_scope},
          onSelectionChanged: (value) {
            setState(() {
              _scope = value.first;
              if (_scope == 'Tenant') _selectedSubscription = null;
            });
          },
          showSelectedIcon: false,
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            textStyle: WidgetStatePropertyAll(
              portalText(size: 12, weight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );

    final refreshControl = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('DATA', style: sectionLabelStyle),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          onPressed: () => setState(() => _lastUpdated = DateTime.now()),
          icon: const Icon(Icons.refresh, size: 15),
          label: const Text('Refresh'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _ink,
            backgroundColor: Colors.white,
            minimumSize: const Size(140, 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            side: const BorderSide(color: _borderColor),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            textStyle: portalText(size: 12, weight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Last updated: ${_formatLastUpdated(_lastUpdated)}',
          overflow: TextOverflow.ellipsis,
          style: portalText(size: 9.5, color: _muted),
        ),
      ],
    );

    final shortDirId = widget.tenantId.length > 22
        ? '${widget.tenantId.substring(0, 19)}...'
        : widget.tenantId;

    final row2 = LayoutBuilder(
      builder: (context, constraints) {
        final quota = Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            Text(
              'Quota',
              style: portalText(
                size: 10.5,
                weight: FontWeight.w700,
                color: const Color(0xFF53677A),
              ),
            ),
            const Tooltip(
              message: 'Directory Object Quota',
              child: Icon(Icons.info_outline, size: 13, color: _muted),
            ),
            SizedBox(
              width: mobile ? 72 : 100,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  value: 396 / 300000,
                  minHeight: 5,
                  backgroundColor: Color(0xFFE8EEF3),
                  color: Color(0xFF2A9D57),
                ),
              ),
            ),
            Text(
              '396 / 300,000',
              overflow: TextOverflow.ellipsis,
              style: portalText(size: 10.5, color: _muted),
            ),
          ],
        );

        final directory = Container(
          height: 36,
          padding: const EdgeInsets.only(left: 10, right: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: _borderColor),
          ),
          child: Row(
            children: [
              Text(
                'Dir ID: ',
                style: portalText(
                  size: 10.5,
                  weight: FontWeight.w700,
                  color: const Color(0xFF53677A),
                ),
              ),
              Expanded(
                child: Text(
                  shortDirId,
                  overflow: TextOverflow.ellipsis,
                  style: portalText(size: 11, color: _muted),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints.tightFor(width: 26, height: 26),
                tooltip: 'Copy Directory ID',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: widget.tenantId));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Directory ID copied'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                icon: const Icon(Icons.copy_outlined, size: 13, color: _muted),
              ),
            ],
          ),
        );

        final subscription = SizedBox(
          height: 36,
          child: DropdownButtonFormField<String>(
            value: _selectedSubscription,
            isExpanded: true,
            onChanged: _scope == 'Subscription'
                ? (value) => setState(() => _selectedSubscription = value)
                : null,
            decoration: InputDecoration(
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              hintText: _scope == 'Subscription'
                  ? 'Select Subscription'
                  : 'Switch to Subscription scope',
              hintStyle: portalText(size: 11, color: _muted),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: const BorderSide(color: _borderColor),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: const BorderSide(color: Color(0xFFE3E9F0)),
              ),
            ),
            items: const [],
          ),
        );

        if (mobile || constraints.maxWidth < 760) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              quota,
              const SizedBox(height: 8),
              directory,
              const SizedBox(height: 8),
              subscription,
            ],
          );
        }

        return Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  quota,
                  const SizedBox(width: 14),
                  Expanded(child: directory),
                ],
              ),
            ),
            const SizedBox(width: 37), // matches vDivider (18 + 1 + 18)
            SizedBox(
              width: rightBlockWidth,
              child: subscription,
            ),
          ],
        );
      },
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 12 : 16,
        vertical: mobile ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.activeMenu == 'Dashboard'
                      ? 'Dashboard / Tenant Overview'
                      : 'Dashboard / ${widget.activeMenu}',
                  overflow: TextOverflow.ellipsis,
                  style: portalText(
                    size: 12,
                    weight: FontWeight.w700,
                    color: const Color(0xFF18283D),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF7EE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle,
                        size: 7, color: Color(0xFF2A9D57)),
                    const SizedBox(width: 6),
                    Text(
                      'Connected',
                      style: portalText(
                        size: 11,
                        weight: FontWeight.w700,
                        color: const Color(0xFF277443),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: widget.onSignOut,
                icon: const Icon(Icons.logout_rounded, size: 15),
                label: const Text('Log Out'),
                style: FilledButton.styleFrom(
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: portalText(size: 11.5, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          mobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    identity,
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [scopeControl, refreshControl],
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: identity),
                    vDivider,
                    SizedBox(
                      width: rightBlockWidth,
                      child: Row(
                        children: [
                          scopeControl,
                          vDivider,
                          Expanded(child: refreshControl),
                        ],
                      ),
                    ),
                  ],
                ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFE5EBF2)),
          const SizedBox(height: 10),
          row2,
        ],
      ),
    );
  }
}

class KpiMetricsGrid extends StatelessWidget {
  const KpiMetricsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns =
            width >= 1024 ? 4 : (width >= 600 ? 2 : (width < 380 ? 1 : 2));
        const cards = <_KpiCard>[
          _KpiCard(
            title: 'Current month spend',
            value: '\$24,860',
            caption: 'Across 7 subscriptions',
            icon: Icons.payments_outlined,
            accent: Color(0xFF087DBE),
          ),
          _KpiCard(
            title: 'Budget forecast',
            value: '\$28,420',
            caption: '14.3% above budget',
            icon: Icons.warning_amber_rounded,
            accent: Color(0xFFC92E45),
          ),
          _KpiCard(
            title: 'Potential savings',
            value: '\$3,840',
            caption: '12 optimization items',
            icon: Icons.savings_outlined,
            accent: Color(0xFF228357),
          ),
          _KpiCard(
            title: 'Active resources',
            value: '187',
            caption: '71 cost-producing',
            icon: Icons.cloud_outlined,
            accent: Color(0xFF087DBE),
          ),
        ];
        final cardWidth = (width - ((columns - 1) * 12)) / columns;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Cost / FinOps',
              style: portalText(size: 26, weight: FontWeight.w800, color: _ink),
            ),
            const SizedBox(height: 4),
            Text(
              'Monitor Azure spend, budgets, forecasts and cost optimization opportunities.',
              style: portalText(size: 13, color: const Color(0xFF66788D)),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: cards
                  .map((card) => SizedBox(width: cardWidth, child: card))
                  .toList(),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, bannerConstraints) {
                final message = Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Color(0xFF805810)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Budget forecast warning',
                            style: portalText(
                              size: 14,
                              weight: FontWeight.w700,
                              color: const Color(0xFF805810),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Projected monthly spend exceeds the configured budget. Review unused resources and reservations.',
                            style: portalText(
                              size: 12.5,
                              color: const Color(0xFF805810),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEDCF8A)),
                  ),
                  child: bannerConstraints.maxWidth < 560
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            message,
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: () {},
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFC92E45),
                                  minimumSize: const Size(0, 40),
                                ),
                                child: const Text('Remediate Now'),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(child: message),
                            const SizedBox(width: 12),
                            FilledButton(
                              onPressed: () {},
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFC92E45),
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                              ),
                              child: const Text('Remediate Now'),
                            ),
                          ],
                        ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String value;
  final String caption;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 112),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE1E7EF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: portalText(
                    size: 12,
                    weight: FontWeight.w600,
                    color: const Color(0xFF66788D),
                  ),
                ),
              ),
              Icon(icon, size: 19, color: accent),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: portalText(
              size: 27,
              weight: FontWeight.w800,
              color: accent,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            caption,
            overflow: TextOverflow.ellipsis,
            style: portalText(size: 11.5, color: const Color(0xFF66788D)),
          ),
        ],
      ),
    );
  }
}

class _MenuPlaceholder extends StatelessWidget {
  const _MenuPlaceholder({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE1E7EF)),
      ),
      child: Text(
        title == 'Dashboard' ? 'Tenant Overview' : '$title dashboard',
        style: portalText(size: 18, weight: FontWeight.w700, color: _ink),
      ),
    );
  }
}
