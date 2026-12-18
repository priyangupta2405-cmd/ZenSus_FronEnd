import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user.dart';
import '../portal/portal_style.dart';
import '../services/auth_service.dart';
import '../services/auth_window.dart';
import '../services/google_auth.dart';
import '../widgets/signed_in_header.dart';
import 'dashboard_page.dart';
import 'zensus_portal.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key, required this.user});

  final User user;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final _authService = AuthService();
  final _inviteEmailController = TextEditingController();
  final _projectNameController = TextEditingController();
  final _projectDescriptionController = TextEditingController();
  final _assignMemberController = TextEditingController();

  bool _signingOut = false;
  bool _busy = false;
  String? _error;
  String? _info;
  List<OrganizationMember> _members = const [];
  List<ProjectAccess> _projects = const [];
  int? _selectedProjectId;

  OrganizationMembership? get _membership => widget.user.primaryMembership;

  @override
  void initState() {
    super.initState();
    _projects = _membership?.projects ?? const [];
    _refreshOrgData();
  }

  @override
  void dispose() {
    _inviteEmailController.dispose();
    _projectNameController.dispose();
    _projectDescriptionController.dispose();
    _assignMemberController.dispose();
    super.dispose();
  }

  Future<void> _refreshOrgData() async {
    final membership = _membership;
    if (membership == null) {
      return;
    }
    final members = await _authService.listMembers(
      organizationId: membership.organizationId,
      email: widget.user.emailId,
    );
    final projects = await _authService.listProjects(
      organizationId: membership.organizationId,
      email: widget.user.emailId,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      if (members.success) {
        _members = members.members;
      }
      if (projects.success) {
        _projects = projects.projects;
        if (_projects.isNotEmpty && _selectedProjectId == null) {
          _selectedProjectId = _projects.first.projectId;
        }
      }
    });
  }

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

  Future<void> _invite() async {
    final membership = _membership;
    if (membership == null) {
      return;
    }
    final email = _inviteEmailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Enter an email to invite');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    final result = await _authService.inviteMember(
      organizationId: membership.organizationId,
      email: email,
      invitedByEmail: widget.user.emailId,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      if (result.success) {
        _info = result.message;
        _inviteEmailController.clear();
      } else {
        _error = result.message;
      }
    });
  }

  Future<void> _createProject() async {
    final membership = _membership;
    if (membership == null) {
      return;
    }
    final name = _projectNameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter a project name');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    final result = await _authService.createProject(
      organizationId: membership.organizationId,
      requestedByEmail: widget.user.emailId,
      name: name,
      description: _projectDescriptionController.text,
    );
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    if (result.success) {
      _projectNameController.clear();
      _projectDescriptionController.clear();
      setState(() => _info = result.message);
      await _refreshOrgData();
      return;
    }
    setState(() => _error = result.message);
  }

  Future<void> _assignAccess() async {
    final projectId = _selectedProjectId;
    final memberEmail = _assignMemberController.text.trim();
    if (projectId == null) {
      setState(() => _error = 'Create or select a project first');
      return;
    }
    if (memberEmail.isEmpty || !memberEmail.contains('@')) {
      setState(() => _error = 'Enter a member email for dashboard access');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    final result = await _authService.assignProjectAccess(
      projectId: projectId,
      requestedByEmail: widget.user.emailId,
      memberEmail: memberEmail,
    );
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    if (result.success) {
      _assignMemberController.clear();
      setState(() => _info = result.message);
      await _refreshOrgData();
      return;
    }
    setState(() => _error = result.message);
  }

  void _openProject(ProjectAccess project) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardPage(user: widget.user, project: project),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final membership = _membership;
    final subscription = membership?.subscription;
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
                    constraints: const BoxConstraints(maxWidth: 860),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'You are signed in',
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
                                'Organization subscription and dashboard access are below.',
                                style: portalText(size: 16, color: PortalColors.muted),
                              ),
                              const SizedBox(height: 24),
                              _DetailRow(label: 'username', value: user.username),
                              _DetailRow(label: 'emailId', value: user.emailId),
                              _DetailRow(label: 'userType', value: user.userType),
                              if (user.serviceOfInterest.isNotEmpty)
                                _DetailRow(label: 'serviceOfInterest', value: user.serviceOfInterest),
                              if (membership != null) ...[
                                _DetailRow(label: 'organization', value: membership.organizationName),
                                _DetailRow(label: 'role', value: membership.role),
                                if (membership.employeeId.isNotEmpty)
                                  _DetailRow(label: 'employeeId', value: membership.employeeId),
                              ],
                              if (subscription != null) ...[
                                _DetailRow(label: 'plan', value: '${subscription.planName} (${subscription.planCode})'),
                                _DetailRow(label: 'subscriptionStatus', value: subscription.status),
                                if (subscription.startedAt.isNotEmpty)
                                  _DetailRow(label: 'startedAt', value: subscription.startedAt),
                                if (subscription.endedAt.isNotEmpty)
                                  _DetailRow(label: 'endedAt', value: subscription.endedAt),
                                _DetailRow(
                                  label: 'seats',
                                  value: '${subscription.seatsUsed} / ${subscription.seatsAssigned}',
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (membership != null) ...[
                          const SizedBox(height: 18),
                          _Card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Projects / dashboards',
                                  style: portalText(size: 20, weight: FontWeight.w800, color: PortalColors.navy),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _projects.isEmpty
                                      ? 'No dashboard access yet. Owners can create a project and assign members.'
                                      : 'Open a project to enter the Azure dashboard workspace.',
                                  style: portalText(size: 14, color: PortalColors.muted),
                                ),
                                const SizedBox(height: 16),
                                if (_projects.isEmpty)
                                  Text('No projects', style: portalText(size: 14, color: PortalColors.heading))
                                else
                                  ..._projects.map(
                                    (project) => Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(
                                          project.name,
                                          style: portalText(size: 15, weight: FontWeight.w700, color: PortalColors.navy),
                                        ),
                                        subtitle: Text(
                                          '${project.permission} access',
                                          style: portalText(size: 13, color: PortalColors.muted),
                                        ),
                                        trailing: FilledButton(
                                          onPressed: () => _openProject(project),
                                          child: const Text('Open'),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                        if (membership?.canManage == true) ...[
                          const SizedBox(height: 18),
                          _Card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Invite member',
                                  style: portalText(size: 20, weight: FontWeight.w800, color: PortalColors.navy),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _inviteEmailController,
                                  decoration: const InputDecoration(labelText: 'Member email'),
                                  keyboardType: TextInputType.emailAddress,
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: FilledButton(
                                    onPressed: _busy ? null : _invite,
                                    child: const Text('Send invite code'),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  'Create project',
                                  style: portalText(size: 20, weight: FontWeight.w800, color: PortalColors.navy),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _projectNameController,
                                  decoration: const InputDecoration(labelText: 'Project name'),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _projectDescriptionController,
                                  decoration: const InputDecoration(labelText: 'Description (optional)'),
                                  maxLines: 3,
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: FilledButton(
                                    onPressed: _busy ? null : _createProject,
                                    child: const Text('Create project'),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  'Assign dashboard access',
                                  style: portalText(size: 20, weight: FontWeight.w800, color: PortalColors.navy),
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<int>(
                                  initialValue: _selectedProjectId,
                                  items: _projects
                                      .map(
                                        (project) => DropdownMenuItem(
                                          value: project.projectId,
                                          child: Text(project.name),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: _busy
                                      ? null
                                      : (value) => setState(() => _selectedProjectId = value),
                                  decoration: const InputDecoration(labelText: 'Project'),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _assignMemberController,
                                  decoration: const InputDecoration(labelText: 'Member email'),
                                  keyboardType: TextInputType.emailAddress,
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: FilledButton(
                                    onPressed: _busy ? null : _assignAccess,
                                    child: const Text('Grant access'),
                                  ),
                                ),
                                if (_members.isNotEmpty) ...[
                                  const SizedBox(height: 24),
                                  Text(
                                    'Members',
                                    style: portalText(size: 18, weight: FontWeight.w800, color: PortalColors.navy),
                                  ),
                                  const SizedBox(height: 12),
                                  ..._members.map(
                                    (member) => Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: _DetailRow(
                                        label: member.role,
                                        value: '${member.username} · ${member.emailId}',
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        if (_info != null) ...[
                          const SizedBox(height: 12),
                          Text(_info!, style: portalText(size: 14, weight: FontWeight.w700, color: PortalColors.navy)),
                        ],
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
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PortalColors.line),
      ),
      child: Padding(padding: const EdgeInsets.all(28), child: child),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 210,
            child: Text(label, style: portalText(size: 14, weight: FontWeight.w700, color: PortalColors.heading)),
          ),
          Expanded(child: Text(value, style: portalText(size: 14, color: PortalColors.ink))),
        ],
      ),
    );
  }
}
