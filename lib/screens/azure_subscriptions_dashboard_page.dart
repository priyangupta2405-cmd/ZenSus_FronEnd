import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../models/user.dart';
import '../portal/portal_style.dart';
import '../services/auth_service.dart';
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

DateTime? _reportTimestamp(dynamic data) {
  if (data is! Map) return null;
  final value = data['syncedAt'];
  if (value is! String) return null;
  return DateTime.tryParse(value)?.toLocal();
}

class AzureSubscriptionsDashboardPage extends StatelessWidget {
  const AzureSubscriptionsDashboardPage({
    super.key,
    required this.user,
    required this.resultJson,
    this.subscriptions = const [],
    this.statusMessage,
    this.signingOut = false,
    this.onSignOut,
  });

  final User user;
  final String resultJson;
  final List<AzureSubscription> subscriptions;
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
        subscriptions: subscriptions,
        statusMessage: statusMessage,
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
    this.subscriptions = const [],
    this.statusMessage,
    this.signingOut = false,
    this.onSignOut,
  });

  final User user;
  final String resultJson;
  final List<AzureSubscription> subscriptions;
  final String? statusMessage;
  final bool signingOut;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return AzureSubscriptionsDashboardPage(
      user: user,
      resultJson: resultJson,
      subscriptions: subscriptions,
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
    required this.subscriptions,
    this.statusMessage,
    required this.signingOut,
    required this.onSignOut,
  });

  final User user;
  final String resultJson;
  final List<AzureSubscription> subscriptions;
  final String? statusMessage;
  final bool signingOut;
  final VoidCallback onSignOut;

  @override
  State<_ResponsiveDashboardShell> createState() =>
      _ResponsiveDashboardShellState();
}

class _ResponsiveDashboardShellState extends State<_ResponsiveDashboardShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _dashboardScrollController = ScrollController(keepScrollOffset: false);
  final _authService = AuthService();
  String _activeMenu = 'Cost / FinOps';
  String? _selectedSubscriptionId;
  CostGuardReportResult? _report;
  DateTime? _lastSyncedAt;
  bool _loadingReport = false;
  String? _reportError;

  @override
  void initState() {
    super.initState();
    _selectedSubscriptionId = widget.subscriptions.isEmpty
        ? null
        : widget.subscriptions.first.id;
    if (_selectedSubscriptionId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadReport());
    }
  }

  @override
  void dispose() {
    _dashboardScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadReport() async {
    final subscriptionId = _selectedSubscriptionId;
    if (subscriptionId == null || subscriptionId.isEmpty) return;
    final organizationId =
        widget.user.primaryOrganizationId ??
        widget.user.primaryMembership?.organizationId;
    final email = widget.user.emailId.trim();
    if (organizationId == null || organizationId <= 0 || email.isEmpty) {
      setState(() {
        _loadingReport = false;
        _report = null;
        _reportError =
            'An organization and user email are required to load Cost Guard.';
      });
      return;
    }
    setState(() {
      _loadingReport = true;
      _reportError = null;
    });
    final result = await _authService.fetchCostGuardReport(
      organizationId: organizationId,
      email: email,
      subscriptionId: subscriptionId,
    );
    if (!mounted || subscriptionId != _selectedSubscriptionId) return;
    setState(() {
      _loadingReport = false;
      _report = result.success ? result : null;
      _reportError = result.success ? null : result.message;
      _lastSyncedAt = result.success ? _reportTimestamp(result.data) : null;
    });
  }

  Future<void> _syncReport() async {
    final subscriptionId = _selectedSubscriptionId;
    if (subscriptionId == null || subscriptionId.isEmpty || _loadingReport) {
      return;
    }
    final organizationId =
        widget.user.primaryOrganizationId ??
        widget.user.primaryMembership?.organizationId;
    final email = widget.user.emailId.trim();
    if (organizationId == null || organizationId <= 0 || email.isEmpty) {
      setState(() {
        _loadingReport = false;
        _report = null;
        _reportError =
            'An organization and user email are required to sync Cost Guard.';
      });
      return;
    }
    setState(() {
      _loadingReport = true;
      _reportError = null;
    });
    final result = await _authService.syncAndFetchCostGuardReport(
      organizationId: organizationId,
      email: email,
      subscriptionId: subscriptionId,
    );
    if (!mounted || subscriptionId != _selectedSubscriptionId) return;
    setState(() {
      _loadingReport = false;
      _report = result.success ? result : null;
      _reportError = result.success ? null : result.message;
      if (result.success) {
        _lastSyncedAt = _reportTimestamp(result.data);
      }
    });
  }

  void _selectSubscription(String? id) {
    if (id == null || id == _selectedSubscriptionId) return;
    setState(() {
      _selectedSubscriptionId = id;
      _report = null;
      _lastSyncedAt = null;
    });
    _loadReport();
  }

  static const _menuItems = <({IconData icon, String label, bool locked})>[
    (icon: Icons.grid_view_rounded, label: 'Dashboard', locked: false),
    (
      icon: Icons.pie_chart_outline_rounded,
      label: 'Cost / FinOps',
      locked: false,
    ),
    (icon: Icons.shield_outlined, label: 'Security', locked: true),

    (icon: Icons.settings_suggest_outlined, label: 'Operations', locked: true),
    (
      icon: Icons.people_outline_rounded,
      label: 'Identity & Access',
      locked: true,
    ),
    (icon: Icons.rule_outlined, label: 'Compliance', locked: true),
    (icon: Icons.description_outlined, label: 'Reports', locked: true),
    (icon: Icons.settings_outlined, label: 'Settings', locked: true),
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
                    onTap: item.locked
                        ? null
                        : () {
                            setState(() => _activeMenu = item.label);
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (_dashboardScrollController.hasClients) {
                                _dashboardScrollController.jumpTo(0);
                              }
                            });
                            if (_scaffoldKey.currentState?.isDrawerOpen ??
                                false) {
                              Navigator.pop(context);
                            }
                          },
                    borderRadius: BorderRadius.circular(9),
                    child: Tooltip(
                      message: item.locked
                          ? '${item.label} (Locked)'
                          : (compact ? item.label : ''),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 10 : 12,
                          vertical: 11,
                        ),
                        child: compact
                            ? Icon(
                                item.locked
                                    ? Icons.lock_outline_rounded
                                    : item.icon,
                                size: 19,
                                color: item.locked
                                    ? Colors.white54
                                    : Colors.white,
                              )
                            : Row(
                                children: [
                                  Icon(
                                    item.icon,
                                    size: 19,
                                    color: item.locked
                                        ? Colors.white54
                                        : Colors.white,
                                  ),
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
                                        color: item.locked
                                            ? Colors.white54
                                            : Colors.white,
                                      ),
                                    ),
                                  ),
                                  if (item.locked) ...[
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.lock_outline_rounded,
                                      size: 15,
                                      color: Colors.white54,
                                    ),
                                  ],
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
            onMenuPressed: mobile
                ? () => _scaffoldKey.currentState?.openDrawer()
                : null,
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!mobile && !tablet) _navigation(),
                if (tablet) _navigation(compact: true),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1440),
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                mobile ? 14 : 22,
                                mobile ? 14 : 16,
                                mobile ? 14 : 22,
                                0,
                              ),
                              child: TenantHeaderBar(
                                organization: organization,
                                tenantId: tenantId,
                                activeMenu: _activeMenu,
                                onSignOut: widget.onSignOut,
                                subscriptions: widget.subscriptions,
                                selectedSubscriptionId: _selectedSubscriptionId,
                                onSubscriptionChanged: _selectSubscription,
                                onRefresh: _syncReport,
                                isRefreshing: _loadingReport,
                                lastSyncedAt: _lastSyncedAt,
                              ),
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                controller: _dashboardScrollController,
                                padding: EdgeInsets.all(mobile ? 14 : 22),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (widget.statusMessage
                                            ?.trim()
                                            .isNotEmpty ==
                                        true) ...[
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFF8E7),
                                          border: Border.all(
                                            color: const Color(0xFFEDCF8A),
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            9,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.info_outline,
                                              color: Color(0xFF805810),
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                widget.statusMessage!,
                                                style: portalText(
                                                  size: 12,
                                                  color: const Color(
                                                    0xFF805810,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                    ],
                                    if (_activeMenu == 'Identity & Access')
                                      SizedBox(
                                        height:
                                            MediaQuery.sizeOf(context).height -
                                            240,
                                        child:
                                            const ZenAiOpsIdentityAccessContent(),
                                      )
                                    else if (_activeMenu == 'Cost / FinOps')
                                      CostGuardReportView(
                                        report: _report,
                                        isLoading: _loadingReport,
                                        errorMessage: _reportError,
                                        subscriptionId: _selectedSubscriptionId,
                                        onRefresh: _syncReport,
                                      )
                                    else
                                      _MenuPlaceholder(title: _activeMenu),
                                  ],
                                ),
                              ),
                            ),
                          ],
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
    required this.subscriptions,
    required this.selectedSubscriptionId,
    required this.onSubscriptionChanged,
    required this.onRefresh,
    this.isRefreshing = false,
    this.lastSyncedAt,
  });

  final Map<String, dynamic>? organization;
  final String tenantId;
  final String activeMenu;
  final VoidCallback onSignOut;
  final List<AzureSubscription> subscriptions;
  final String? selectedSubscriptionId;
  final ValueChanged<String?> onSubscriptionChanged;
  final Future<void> Function() onRefresh;
  final bool isRefreshing;
  final DateTime? lastSyncedAt;

  @override
  State<TenantHeaderBar> createState() => _TenantHeaderBarState();
}

class _TenantHeaderBarState extends State<TenantHeaderBar> {
  String _scope = 'Subscription';

  String _formatLastUpdated(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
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
    final tenantName = _text(
      widget.organization,
      'displayName',
      'Microsoft Azure tenant',
    );
    final region = _text(widget.organization, 'countryLetterCode', 'IN');
    final city = _text(
      widget.organization,
      'city',
      'Location not available',
    ).replaceAll(RegExp(r',\s*$'), '');
    final domains = widget.organization?['verifiedDomains'] is List
        ? (widget.organization!['verifiedDomains'] as List)
              .whereType()
              .map((item) => item['name']?.toString() ?? '')
              .where((item) => item.isNotEmpty)
              .toList()
        : <String>[];
    final primaryDomain = domains.isEmpty
        ? 'No verified domain'
        : domains.first;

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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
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
          onPressed: widget.isRefreshing ? null : widget.onRefresh,
          icon: widget.isRefreshing
              ? const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh, size: 15),
          label: Text(widget.isRefreshing ? 'Syncing...' : 'Refresh'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _ink,
            backgroundColor: Colors.white,
            minimumSize: const Size(140, 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            side: const BorderSide(color: _borderColor),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            textStyle: portalText(size: 12, weight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Last updated: ${widget.lastSyncedAt == null ? '—' : _formatLastUpdated(widget.lastSyncedAt!)}',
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
                constraints: const BoxConstraints.tightFor(
                  width: 26,
                  height: 26,
                ),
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
            value: widget.selectedSubscriptionId,
            isExpanded: true,
            onChanged:
                _scope == 'Subscription' && widget.subscriptions.isNotEmpty
                ? widget.onSubscriptionChanged
                : null,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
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
            items: widget.subscriptions
                .map(
                  (subscription) => DropdownMenuItem<String>(
                    value: subscription.id,
                    child: Text(
                      subscription.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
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
            const SizedBox(width: 37),
            SizedBox(width: rightBlockWidth, child: subscription),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '● Connected',
                  style: portalText(
                    size: 11,
                    weight: FontWeight.w600,
                    color: const Color(0xFF027A48),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: widget.onSignOut,
                icon: const Icon(Icons.logout_rounded, size: 14),
                label: const Text('Log Out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF18283D),
                  side: const BorderSide(color: _borderColor),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: const Size(0, 30),
                  textStyle: portalText(size: 11.5, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (mobile) ...[
            identity,
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [scopeControl, refreshControl],
            ),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: identity),
                vDivider,
                SizedBox(
                  width: rightBlockWidth,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: scopeControl),
                      const SizedBox(width: 14),
                      refreshControl,
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          row2,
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
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: Text(
        '$title view coming soon.',
        style: portalText(size: 13.5, color: _muted),
      ),
    );
  }
}

class CostGuardReportView extends StatelessWidget {
  const CostGuardReportView({
    super.key,
    required this.report,
    required this.isLoading,
    required this.errorMessage,
    required this.subscriptionId,
    required this.onRefresh,
  });

  final CostGuardReportResult? report;
  final bool isLoading;
  final String? errorMessage;
  final String? subscriptionId;
  final Future<void> Function() onRefresh;

  static final _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String _fmtInr(num value) => _inr.format(value.round());

  static double _num(Map<String, dynamic> map, String key) {
    final v = map[key];
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? 0.0;
  }

  static String? _str(Map<String, dynamic> map, String key) {
    final v = map[key]?.toString().trim();
    return (v == null || v.isEmpty) ? null : v;
  }

  static Map<String, dynamic> _extractPayload(CostGuardReportResult r) {
    final d = r as dynamic;
    try {
      if (d.data is Map) return Map<String, dynamic>.from(d.data as Map);
    } catch (_) {}
    try {
      if (d.payload is Map) return Map<String, dynamic>.from(d.payload as Map);
    } catch (_) {}
    try {
      if (d.raw is Map) return Map<String, dynamic>.from(d.raw as Map);
    } catch (_) {}
    try {
      if (d.report is Map) return Map<String, dynamic>.from(d.report as Map);
    } catch (_) {}
    try {
      final json = d.toJson();
      if (json is Map) return Map<String, dynamic>.from(json);
    } catch (_) {}
    return {};
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading && report == null) {
      return Container(
        height: 360,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borderColor),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Loading Cost Guard report...'),
          ],
        ),
      );
    }

    if (errorMessage != null && report == null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF5C2C2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Unable to load Cost Guard report',
              style: portalText(
                size: 14,
                weight: FontWeight.w700,
                color: const Color(0xFF9B2C2C),
              ),
            ),
            const SizedBox(height: 6),
            Text(errorMessage!, style: portalText(size: 12, color: _ink)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (report == null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borderColor),
        ),
        child: Row(
          children: [
            const Icon(Icons.pie_chart_outline_rounded, color: _muted),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                subscriptionId == null
                    ? 'Select an Azure subscription to view its Cost Guard report.'
                    : 'No Cost Guard snapshot found yet for this subscription.',
                style: portalText(size: 13, color: _ink),
              ),
            ),
            if (subscriptionId != null)
              OutlinedButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.sync, size: 15),
                label: const Text('Sync Now'),
              ),
          ],
        ),
      );
    }

    final payload = _extractPayload(report!);
    final summary = payload['summary'] is Map
        ? Map<String, dynamic>.from(payload['summary'] as Map)
        : <String, dynamic>{};
    final rawServices = payload['topServices'] is List
        ? (payload['topServices'] as List)
              .whereType()
              .map((m) => Map<String, dynamic>.from(m))
              .toList()
        : const [];

    final mtdCost = _num(summary, 'mtdCost');
    final yesterdaySpend = _num(summary, 'yesterdaySpend');
    final azureForecast = _num(summary, 'azureForecast');
    final zenAiOpsPrediction = _num(summary, 'zenAiOpsPrediction');
    final monthlyBudget = _num(summary, 'monthlyBudget');
    final overrun = summary.containsKey('predictedOverrun')
        ? _num(summary, 'predictedOverrun')
        : (zenAiOpsPrediction - monthlyBudget);

    final riskStatus = _str(summary, 'riskStatus') ?? '';
    final isOverBudget = riskStatus == 'HIGH_RISK' || overrun > 0;
    final isWatch =
        riskStatus == 'WATCH' ||
        (!isOverBudget &&
            monthlyBudget > 0 &&
            overrun.abs() <= monthlyBudget * 0.05);

    final riskColor = isOverBudget
        ? const Color(0xFF9B2C2C)
        : isWatch
        ? const Color(0xFFD97706)
        : const Color(0xFF1F6F54);
    final riskLabel = isOverBudget
        ? 'HIGH RISK'
        : isWatch
        ? 'WATCH'
        : 'NORMAL';
    final riskMessage =
        _str(summary, 'riskMessage') ??
        (isOverBudget
            ? 'Current trajectory is projected to close the month ${_fmtInr(overrun.abs())} over budget.'
            : 'Current trajectory is projected to stay within the monthly budget.');

    final chartMax =
        math.max(
          math.max(monthlyBudget, azureForecast),
          math.max(zenAiOpsPrediction, mtdCost),
        ) *
        1.08;
    final safeMax = chartMax <= 0 ? 1.0 : chartMax;

    final trendPct = _num(summary, 'trend7DayPercent');
    final trendDirection = _str(summary, 'trendDirection')?.toUpperCase();
    final trendUp =
        trendDirection == 'UP' || (trendDirection == null && trendPct > 0);
    final trendDown =
        trendDirection == 'DOWN' || (trendDirection == null && trendPct < 0);
    final trendSummary =
        _str(summary, 'trendSummary') ??
        (trendUp
            ? 'Daily spend is running above the trailing 7-day average, putting upward pressure on the month-end projection.'
            : 'Daily spend is running below the trailing 7-day average, easing pressure on the month-end projection.');

    final topService = rawServices.isNotEmpty ? rawServices.first : null;
    final topDriverName =
        _str(summary, 'topDriverService') ??
        (topService != null ? _str(topService, 'serviceName') : null);
    final topDriverCost = topService != null ? _num(topService, 'cost') : 0.0;

    final recommendedAction = topDriverName != null && topDriverCost > 0
        ? 'Review $topDriverName utilization. At ${_fmtInr(topDriverCost)} month-to-date, $topDriverName is the single largest driver of the projected overrun and the first place to look for right-sizing or scaling savings.'
        : (_str(summary, 'recommendedAction') ??
              'Review top spend drivers and apply budget controls.');

    const servicePalette = [
      Color(0xFF1F4E5F),
      Color(0xFF3F7D8C),
      Color(0xFF699499),
      Color(0xFF9FB8BC),
      Color(0xFFCFC6B8),
    ];

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: riskColor,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    riskLabel,
                    style: portalText(
                      size: 10,
                      weight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    riskMessage,
                    style: portalText(
                      size: 12,
                      weight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ZenAiOps predicted overrun vs monthly budget',
                            style: portalText(size: 11.5, color: _muted),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${overrun >= 0 ? '+' : '-'}${_fmtInr(overrun.abs())}',
                            style: portalText(
                              size: 36,
                              weight: FontWeight.w800,
                              color: isOverBudget
                                  ? const Color(0xFF9B2C2C)
                                  : const Color(0xFF1F6F54),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _fmtInr(yesterdaySpend),
                          style: portalText(
                            size: 20,
                            weight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                        Text(
                          'spend yesterday',
                          style: portalText(size: 11, color: _muted),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(height: 1, color: Color(0xFFEAECEF)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'MONTH-END POSITION AGAINST BUDGET',
                      style: portalText(
                        size: 10,
                        weight: FontWeight.w700,
                        color: _muted,
                        letterSpacing: 0.6,
                      ),
                    ),
                    Text(
                      'Budget ${_fmtInr(monthlyBudget)}',
                      style: portalText(
                        size: 11,
                        weight: FontWeight.w600,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _BudgetBarRow(
                  label: 'Spent to date',
                  value: mtdCost,
                  budget: monthlyBudget,
                  max: safeMax,
                  barColor: const Color(0xFF3F7D8C),
                  formattedValue: _fmtInr(mtdCost),
                ),
                const SizedBox(height: 10),
                _BudgetBarRow(
                  label: 'Azure native forecast',
                  value: azureForecast,
                  budget: monthlyBudget,
                  max: safeMax,
                  barColor: const Color(0xFF699499),
                  formattedValue: _fmtInr(azureForecast),
                ),
                const SizedBox(height: 10),
                _BudgetBarRow(
                  label: 'ZenAiOps prediction',
                  value: zenAiOpsPrediction,
                  budget: monthlyBudget,
                  max: safeMax,
                  barColor: isOverBudget
                      ? const Color(0xFF9B2C2C)
                      : const Color(0xFF1F6F54),
                  formattedValue: _fmtInr(zenAiOpsPrediction),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFBFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Row(
                    children: [
                      _KpiStripItem(label: 'MTD COST', value: _fmtInr(mtdCost)),
                      _KpiStripItem(
                        label: 'YESTERDAY',
                        value: _fmtInr(yesterdaySpend),
                      ),
                      _KpiStripItem(
                        label: 'AZURE FORECAST',
                        value: _fmtInr(azureForecast),
                      ),
                      _KpiStripItem(
                        label: 'ZENAIOPS PREDICTION',
                        value: _fmtInr(zenAiOpsPrediction),
                      ),
                      _KpiStripItem(
                        label: 'MONTHLY BUDGET',
                        value: _fmtInr(monthlyBudget),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Where the spend is going',
                      style: portalText(
                        size: 13.5,
                        weight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    Text(
                      'Share of month-to-date cost, ${_fmtInr(mtdCost)}',
                      style: portalText(size: 11, color: _muted),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < rawServices.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 140,
                          child: Text(
                            _str(rawServices[i], 'serviceName') ?? 'Unknown',
                            overflow: TextOverflow.ellipsis,
                            style: portalText(size: 12, color: _ink),
                          ),
                        ),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final cost = _num(rawServices[i], 'cost');
                              final fraction = mtdCost > 0
                                  ? (cost / mtdCost).clamp(0.0, 1.0)
                                  : 0.0;
                              return Container(
                                height: 14,
                                alignment: Alignment.centerLeft,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                child: FractionallySizedBox(
                                  widthFactor: fraction,
                                  child: Container(
                                    color:
                                        servicePalette[i.clamp(
                                          0,
                                          servicePalette.length - 1,
                                        )],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        SizedBox(
                          width: 82,
                          child: Text(
                            _fmtInr(_num(rawServices[i], 'cost')),
                            textAlign: TextAlign.right,
                            style: portalText(
                              size: 12,
                              weight: FontWeight.w600,
                              color: _ink,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 52,
                          child: Text(
                            '${_num(rawServices[i], 'sharePercent').toStringAsFixed(1)}%',
                            textAlign: TextAlign.right,
                            style: portalText(size: 11.5, color: _muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                const Divider(height: 1, color: Color(0xFFEAECEF)),
                const SizedBox(height: 18),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '7-DAY TREND',
                              style: portalText(
                                size: 9.5,
                                weight: FontWeight.w700,
                                color: _muted,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${trendUp
                                  ? '↑'
                                  : trendDown
                                  ? '↓'
                                  : '→'} ${trendPct.abs().toStringAsFixed(1)}%',
                              style: portalText(
                                size: 22,
                                weight: FontWeight.w800,
                                color: trendUp
                                    ? const Color(0xFF9B2C2C)
                                    : trendDown
                                    ? const Color(0xFF1F6F54)
                                    : _muted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              trendSummary,
                              style: portalText(size: 11.5, color: _muted),
                            ),
                          ],
                        ),
                      ),
                      const VerticalDivider(
                        width: 36,
                        color: Color(0xFFEAECEF),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.only(left: 14),
                          decoration: const BoxDecoration(
                            border: Border(
                              left: BorderSide(
                                color: Color(0xFFD97706),
                                width: 3,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'RECOMMENDED ACTION',
                                style: portalText(
                                  size: 9.5,
                                  weight: FontWeight.w700,
                                  color: _muted,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                recommendedAction,
                                style: portalText(size: 12, color: _ink),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

class _BudgetBarRow extends StatelessWidget {
  const _BudgetBarRow({
    required this.label,
    required this.value,
    required this.budget,
    required this.max,
    required this.barColor,
    required this.formattedValue,
  });

  final String label;
  final double value;
  final double budget;
  final double max;
  final Color barColor;
  final String formattedValue;

  @override
  Widget build(BuildContext context) {
    final fillRatio = (value / max).clamp(0.0, 1.0);
    final budgetRatio = (budget / max).clamp(0.0, 1.0);

    return Row(
      children: [
        SizedBox(
          width: 145,
          child: Text(label, style: portalText(size: 12, color: _ink)),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final trackWidth = constraints.maxWidth;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 16,
                    width: trackWidth,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        height: 16,
                        width: trackWidth * fillRatio,
                        color: barColor,
                      ),
                    ),
                  ),
                  if (budget > 0)
                    Positioned(
                      left: (trackWidth * budgetRatio) - 1,
                      top: -3,
                      bottom: -3,
                      child: Container(
                        width: 2,
                        color: const Color(0xFFD97706),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(width: 14),
        SizedBox(
          width: 84,
          child: Text(
            formattedValue,
            textAlign: TextAlign.right,
            style: portalText(size: 12, weight: FontWeight.w600, color: _ink),
          ),
        ),
      ],
    );
  }
}

class _KpiStripItem extends StatelessWidget {
  const _KpiStripItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: portalText(
              size: 9.5,
              weight: FontWeight.w700,
              color: _muted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: portalText(size: 16, weight: FontWeight.w800, color: _ink),
          ),
        ],
      ),
    );
  }
}
