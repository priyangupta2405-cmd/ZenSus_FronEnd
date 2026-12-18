import 'package:flutter/material.dart';

import '../portal/portal_style.dart';

/// Identity & Access body ported from `cloud-identity-dashboard-1.html` (sample metrics).
class ZenAiOpsIdentityAccessContent extends StatefulWidget {
  const ZenAiOpsIdentityAccessContent({super.key});

  @override
  State<ZenAiOpsIdentityAccessContent> createState() => _ZenAiOpsIdentityAccessContentState();
}

class _ZenAiOpsIdentityAccessContentState extends State<ZenAiOpsIdentityAccessContent> {
  static const _ink = Color(0xFF132E50);
  static const _muted = Color(0xFF66788D);
  static const _line = Color(0xFFE2E8F0);
  static const _blue = Color(0xFF087DBE);
  static const _blueDark = Color(0xFF076DA7);
  static const _red = Color(0xFFC92E45);
  static const _green = Color(0xFF228357);

  String _appQuery = '';
  String _category = 'All';
  String _period = '7D';

  static const _roles = <(String, int)>[
    ('Standard User', 65),
    ('Azure AD Joined Device Local Administrator', 1),
    ('Cloud Device Administrator', 1),
    ('Global Administrator', 1),
    ('Global Reader', 1),
  ];

  static const _apps = <({String name, String id, String type})>[
    (name: '[Storage Account] optimaltnwuserprofile.file.core.windows.net', id: 'demo-app-001', type: 'AzureADMyOrg'),
    (name: '[Storage Account] tnwcluserdata.file.core.windows.net', id: 'demo-app-002', type: 'AzureADMyOrg'),
    (name: 'P2P Server', id: 'demo-app-003', type: 'AzureADMyOrg'),
    (name: '[Storage Account] uaeprofilestorage.file.core.windows.net', id: 'demo-app-004', type: 'AzureADMyOrg'),
    (name: '[Storage Account] optimalinnovationuserstg.file.core.windows.net', id: 'demo-app-005', type: 'AzureADMyOrg'),
  ];

  static const _activity = <({String title, String category, int minutes, String detail})>[
    (title: 'Add member to group', category: 'Role', minutes: 30, detail: 'Group.ObjectID: demo-group-001'),
    (title: 'Add user', category: 'User', minutes: 30, detail: 'AccountEnabled: true'),
    (title: 'Update PasswordProfile', category: 'Auth', minutes: 30, detail: 'ForceChangePassword: True'),
    (title: 'Validate Password', category: 'Auth', minutes: 30, detail: 'Configuration updated'),
    (title: 'Application registration', category: 'Application', minutes: 220, detail: 'Application: demo-app-003'),
    (title: 'Update user properties', category: 'User', minutes: 1440, detail: 'Directory profile updated'),
  ];

  static const _totals = <String, List<int>>{
    'All': [12, 51, 203],
    'Auth': [5, 20, 76],
    'User': [3, 14, 57],
    'Application': [2, 9, 36],
    'Role': [2, 8, 34],
  };

  List<({String name, String id, String type})> get _filteredApps {
    final q = _appQuery.trim().toLowerCase();
    if (q.isEmpty) {
      return _apps;
    }
    return _apps
        .where((a) => a.name.toLowerCase().contains(q) || a.id.toLowerCase().contains(q) || a.type.toLowerCase().contains(q))
        .toList();
  }

  int get _eventCount {
    final idx = ['24H', '7D', '30D'].indexOf(_period);
    return _totals[_category]![idx];
  }

  List<({String title, String category, int minutes, String detail})> get _filteredActivity {
    final maxMinutes = switch (_period) {
      '24H' => 1440,
      '30D' => 43200,
      _ => 10080,
    };
    return _activity.where((e) {
      if (_category != 'All' && e.category != _category) {
        return false;
      }
      return e.minutes <= maxMinutes;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _pageHeader(),
        const SizedBox(height: 18),
        _metricsRow(wide),
        const SizedBox(height: 18),
        _warningBanner(),
        const SizedBox(height: 18),
        if (wide) _riskGridRow() else ...[_riskDistributionCard(), const SizedBox(height: 16), _directoryRolesCard()],
        const SizedBox(height: 18),
        _applicationInventory(),
        const SizedBox(height: 18),
        if (wide) _lowerGridRow() else ...[_investigationConsole(), const SizedBox(height: 16), _activityFeed()],
      ],
    );
  }

  Widget _pageHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Identity & Access', style: portalText(size: 30, weight: FontWeight.w800, color: _ink, height: 1.15)),
              const SizedBox(height: 6),
              Text(
                'Monitor identity security, directory roles and application activity.',
                style: portalText(size: 13, color: _muted),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(color: const Color(0xFFE4EDF5), borderRadius: BorderRadius.circular(10)),
          child: Text('Microsoft Entra ID', style: portalText(size: 12, weight: FontWeight.w600, color: const Color(0xFF53677A))),
        ),
      ],
    );
  }

  Widget _metricsRow(bool wide) {
    final children = [
      _metricCard(title: 'Total users', value: '69', caption: 'Directory identities', icon: Icons.badge_outlined, risk: false, good: false),
      _metricCard(title: 'MFA disabled', value: '5', caption: 'High risk · 7.2% of users', icon: Icons.error_outline, risk: true, good: false),
      _metricCard(title: 'Compliant users', value: '64', caption: '92.8% of users', icon: Icons.check_circle_outline, risk: false, good: true),
      _metricCard(title: 'Applications', value: '7', caption: 'Registered applications', icon: Icons.apps_outlined, risk: false, good: false),
    ];
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 14),
            Expanded(child: children[i]),
          ],
        ],
      );
    }
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: children[0]),
            const SizedBox(width: 14),
            Expanded(child: children[1]),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: children[2]),
            const SizedBox(width: 14),
            Expanded(child: children[3]),
          ],
        ),
      ],
    );
  }

  Widget _metricCard({
    required String title,
    required String value,
    required String caption,
    required IconData icon,
    required bool risk,
    required bool good,
  }) {
    final valueColor = risk ? _red : (good ? _green : _ink);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x08193652), blurRadius: 7, offset: Offset(0, 2))],
      ),
      child: Stack(
        children: [
          if (risk)
            const Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: SizedBox(width: 4, child: ColoredBox(color: _red)),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 18, 19, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: portalText(size: 13, weight: FontWeight.w600, color: _muted)),
                const SizedBox(height: 8),
                Text(value, style: portalText(size: 34, weight: FontWeight.w800, color: valueColor, height: 1.2)),
                const SizedBox(height: 4),
                Text(caption, style: portalText(size: 12, color: _muted)),
              ],
            ),
          ),
          Positioned(
            right: 16,
            top: 18,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: risk ? const Color(0xFFFCEBF0) : (good ? const Color(0xFFE4F5EB) : const Color(0xFFE7F3FC)),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 18, color: risk ? _red : (good ? _green : _blue)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _warningBanner() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E7),
        border: Border.all(color: const Color(0xFFEDCF8A)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: Color(0xFF805810), size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Financial risk alert · Microsoft refund warning',
                  style: portalText(size: 14, weight: FontWeight.w700, color: const Color(0xFF805810)),
                ),
                const SizedBox(height: 4),
                Text(
                  'MFA is disabled for 5 users. Review tenant security and applicable Microsoft support and refund policies.',
                  style: portalText(size: 13, color: const Color(0xFF805810)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _riskGridRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _riskDistributionCard()),
        const SizedBox(width: 16),
        Expanded(flex: 115, child: _directoryRolesCard()),
      ],
    );
  }

  Widget _riskDistributionCard() {
    return _panelCard(
      title: 'Identity risk distribution',
      titleBadge: ('High risk', const Color(0xFFFCEBF0), const Color(0xFFBD2941)),
      footer: Row(
        children: [
          Expanded(child: Text('Recommended: enforce MFA.', style: portalText(size: 12, color: _muted))),
          FilledButton(
            onPressed: () {},
            style: FilledButton.styleFrom(backgroundColor: _red, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
            child: Text('Review remediation', style: portalText(size: 13, weight: FontWeight.w700, color: Colors.white)),
          ),
        ],
      ),
      body: Row(
        children: [
          SizedBox(
            width: 122,
            height: 122,
            child: CustomPaint(
              painter: _DonutPainter(color: _red),
              child: Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('5', style: portalText(size: 29, weight: FontWeight.w800, color: _red)),
                      Text('At-risk users', style: portalText(size: 11, color: const Color(0xFF546579))),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Impact analysis', style: portalText(size: 14, weight: FontWeight.w700, color: _ink)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Text('Standard user', style: portalText(size: 12, color: _muted))),
                    Text('5 users', style: portalText(size: 12, weight: FontWeight.w700, color: _red)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: const LinearProgressIndicator(value: 1, minHeight: 9, backgroundColor: Color(0xFFF0D9DD), color: _red),
                ),
                const SizedBox(height: 10),
                Text('MFA is not enabled on these accounts.', style: portalText(size: 12, color: _muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _directoryRolesCard() {
    return _panelCard(
      title: 'Directory role breakdown',
      titleBadge: ('Users', const Color(0xFFE4EDF5), const Color(0xFF53677A)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (name, count) in _roles) ...[
            _roleRow(name, count, 65),
            const SizedBox(height: 9),
          ],
          const Divider(color: _line, height: 24),
          Wrap(
            spacing: 18,
            runSpacing: 8,
            children: [
              Text.rich(TextSpan(text: 'Foreign users ', style: portalText(size: 12, color: _muted), children: [TextSpan(text: '0', style: portalText(size: 12, weight: FontWeight.w700, color: _ink))])),
              Text.rich(TextSpan(text: 'Service principals ', style: portalText(size: 12, color: _muted), children: [TextSpan(text: '0', style: portalText(size: 12, weight: FontWeight.w700, color: _ink))])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roleRow(String name, int count, int max) {
    final fraction = count / max;
    return Row(
      children: [
        Expanded(child: Text(name, style: portalText(size: 12, color: _ink), maxLines: 2, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 10),
        SizedBox(
          width: 90,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(value: fraction, minHeight: 6, backgroundColor: const Color(0xFFE8EEF3), color: const Color(0xFF3C95C8)),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(width: 28, child: Text('$count', textAlign: TextAlign.right, style: portalText(size: 12, weight: FontWeight.w700, color: _ink))),
      ],
    );
  }

  Widget _applicationInventory() {
    final filtered = _filteredApps;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x08193652), blurRadius: 7, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Row(
              children: [
                Expanded(child: Text('Application inventory', style: portalText(size: 15, weight: FontWeight.w700, color: _ink))),
                SizedBox(
                  width: 220,
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search applications',
                      isDense: true,
                      filled: true,
                      fillColor: const Color(0xFFF9FBFD),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _line)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    onChanged: (v) => setState(() => _appQuery = v),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(onPressed: () {}, child: const Text('Export CSV')),
              ],
            ),
          ),
          const Divider(height: 1, color: _line),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    children: [
                      Expanded(flex: 5, child: Text('Application name', style: portalText(size: 12, weight: FontWeight.w600, color: _muted))),
                      Expanded(flex: 3, child: Text('App ID', style: portalText(size: 12, weight: FontWeight.w600, color: _muted))),
                      Expanded(flex: 2, child: Text('Type', style: portalText(size: 12, weight: FontWeight.w600, color: _muted))),
                    ],
                  ),
                ),
                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text('No matching applications', style: portalText(color: _muted)),
                  )
                else
                  for (final a in filtered) ...[
                    const Divider(height: 1, color: _line),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: Text(a.name, style: portalText(size: 13, color: _ink))),
                          Expanded(flex: 3, child: Text(a.id, style: portalText(size: 12, color: _muted))),
                          Expanded(
                            flex: 2,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                decoration: BoxDecoration(color: const Color(0xFFE8F3FC), borderRadius: BorderRadius.circular(5)),
                                child: Text(a.type, style: portalText(size: 11, weight: FontWeight.w700, color: const Color(0xFF12689F))),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: Text(
              '${filtered.length} of ${_apps.length} sample inventory entries · 7 total applications reported',
              style: portalText(size: 12, color: _muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _lowerGridRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _investigationConsole()),
        const SizedBox(width: 16),
        Expanded(flex: 110, child: _activityFeed()),
      ],
    );
  }

  Widget _investigationConsole() {
    return _panelCard(
      title: 'Investigation console',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('FILTER CATEGORY', style: portalText(size: 11, weight: FontWeight.w700, color: _muted, letterSpacing: 0.7)),
          const SizedBox(height: 8),
          _filterChips(_totals.keys.toList(), _category, (v) => setState(() => _category = v)),
          const SizedBox(height: 14),
          Text('TIME HORIZON', style: portalText(size: 11, weight: FontWeight.w700, color: _muted, letterSpacing: 0.7)),
          const SizedBox(height: 8),
          _filterChips(const ['24H', '7D', '30D'], _period, (v) => setState(() => _period = v)),
          const SizedBox(height: 17),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFEDF6FE),
              border: Border.all(color: const Color(0xFFDAEAFA)),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Column(
              children: [
                Text('Events detected', style: portalText(size: 12, color: _muted)),
                const SizedBox(height: 6),
                Text('$_eventCount', style: portalText(size: 34, weight: FontWeight.w800, color: _ink)),
                const SizedBox(height: 4),
                Text(
                  '${_category == 'All' ? 'All categories' : _category} · Last ${_period == '24H' ? '24 hours' : _period == '30D' ? '30 days' : '7 days'}',
                  style: portalText(size: 12, color: _muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityFeed() {
    final list = _filteredActivity;
    return _panelCard(
      title: 'Activity feed',
      titleAction: TextButton(onPressed: () {}, child: Text('View all', style: portalText(size: 12, weight: FontWeight.w600, color: _blueDark))),
      footer: OutlinedButton(onPressed: () {}, child: const Text('Explore all logs')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: list.isEmpty
            ? [Padding(padding: const EdgeInsets.all(24), child: Text('No matching sample events.', style: portalText(color: _muted)))]
            : list.map(_activityTile).toList(),
      ),
    );
  }

  Widget _activityTile(({String title, String category, int minutes, String detail}) e) {
    final timeLabel = e.minutes < 60 ? '${e.minutes} min ago' : '${(e.minutes / 60).round()} hr ago';
    return Padding(
      padding: const EdgeInsets.only(left: 19, bottom: 17),
      child: DecoratedBox(
        decoration: const BoxDecoration(border: Border(left: BorderSide(color: Color(0xFFD9E4EE)))),
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(e.title, style: portalText(size: 13, weight: FontWeight.w700, color: _ink))),
                  Text(timeLabel, style: portalText(size: 11, color: _muted)),
                ],
              ),
              Text('Actor: System process · ${e.category}', style: portalText(size: 12, color: _muted)),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
                decoration: const BoxDecoration(
                  color: Color(0xFFF2F5F8),
                  border: Border(left: BorderSide(color: Color(0xFF479BCD), width: 2)),
                ),
                child: Text(e.detail, style: portalText(size: 11, color: _ink)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChips(List<String> values, String selected, ValueChanged<String> onSelect) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: values
          .map(
            (v) => FilterChip(
              label: Text(v),
              selected: selected == v,
              onSelected: (_) => onSelect(v),
              selectedColor: const Color(0xFFE3F2FD),
              checkmarkColor: const Color(0xFF086EAA),
              labelStyle: portalText(
                size: 12,
                weight: FontWeight.w600,
                color: selected == v ? const Color(0xFF086EAA) : const Color(0xFF5A6E81),
              ),
              side: BorderSide(color: selected == v ? const Color(0xFFA9D5F0) : Colors.transparent),
              backgroundColor: const Color(0xFFEDF1F5),
            ),
          )
          .toList(),
    );
  }

  Widget _panelCard({
    required String title,
    (String, Color, Color)? titleBadge,
    Widget? titleAction,
    required Widget body,
    Widget? footer,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x08193652), blurRadius: 7, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Row(
              children: [
                Expanded(child: Text(title, style: portalText(size: 15, weight: FontWeight.w700, color: _ink))),
                if (titleBadge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                    decoration: BoxDecoration(color: titleBadge.$2, borderRadius: BorderRadius.circular(10)),
                    child: Text(titleBadge.$1, style: portalText(size: 12, weight: FontWeight.w600, color: titleBadge.$3)),
                  ),
                ?titleAction,
              ],
            ),
          ),
          const Divider(height: 1, color: _line),
          Padding(padding: const EdgeInsets.all(20), child: body),
          if (footer != null) ...[
            const Divider(height: 1, color: _line),
            Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 14), child: footer),
          ],
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13;
    canvas.drawArc(Rect.fromLTWH(0, 0, size.width, size.height), 0, 6.28318, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}