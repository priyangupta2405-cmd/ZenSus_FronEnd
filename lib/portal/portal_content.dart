import 'package:flutter/material.dart';

import 'portal_style.dart';

const portalPlanOptions = [
  'Help me choose',
  'Bronze — Monitor',
  'Silver — Manage',
  'Gold — Optimize & Secure',
  'Azure Assessment',
];

class PortalService {
  const PortalService({
    required this.title,
    required this.body,
    required this.image,
    required this.imageLabel,
    required this.icon,
  });

  final String title;
  final String body;
  final String image;
  final String imageLabel;
  final IconData icon;
}

class PortalPlan {
  const PortalPlan({
    required this.name,
    required this.tagline,
    required this.summary,
    required this.coverage,
    required this.features,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    this.featured = false,
  });

  final String name;
  final String tagline;
  final String summary;
  final String coverage;
  final List<String> features;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final bool featured;
}

class CompareRow {
  const CompareRow(this.area, this.bronze, this.silver, this.gold);

  final String area;
  final String bronze;
  final String silver;
  final String gold;
}

class PortalStep {
  const PortalStep(this.number, this.title, this.body);

  final String number;
  final String title;
  final String body;
}

const portalServices = [
  PortalService(
    title: 'Monitoring & Availability',
    body:
        'Monitor Azure resources, service health and alerts to identify issues early and support dependable workloads.',
    image: 'assets/portal/monitoring.jpg',
    imageLabel: 'Server racks in a modern data center',
    icon: Icons.dns_outlined,
  ),
  PortalService(
    title: 'FinOps & Cost Optimization',
    body:
        'Review spending, resource utilization and commitment opportunities to make better-informed cloud cost decisions.',
    image: 'assets/portal/finops.jpg',
    imageLabel: 'Analytics dashboards and business performance charts',
    icon: Icons.show_chart,
  ),
  PortalService(
    title: 'Security & Identity',
    body:
        'Improve visibility into security alerts, access permissions, RBAC assignments and vulnerability findings.',
    image: 'assets/portal/security.jpg',
    imageLabel: 'Digital security concept with a laptop and lock',
    icon: Icons.verified_user_outlined,
  ),
  PortalService(
    title: 'Patch & Vulnerability Management',
    body:
        'Assess patch requirements, track findings and coordinate remediation through agreed change processes.',
    image: 'assets/portal/patch.jpg',
    imageLabel: 'Technology hardware and connected components',
    icon: Icons.memory_outlined,
  ),
  PortalService(
    title: 'Backup & Disaster Recovery',
    body:
        'Track backup status, investigate failures and review recovery readiness according to your service tier.',
    image: 'assets/portal/backup.jpg',
    imageLabel: 'Engineer working with technical equipment',
    icon: Icons.health_and_safety_outlined,
  ),
  PortalService(
    title: 'Reporting & Service Reviews',
    body:
        'Receive structured reports and service reviews to understand operational performance, risks and next steps.',
    image: 'assets/portal/reporting.jpg',
    imageLabel: 'IT professionals collaborating around computers',
    icon: Icons.desktop_windows_outlined,
  ),
];

const portalPlans = [
  PortalPlan(
    name: 'Bronze',
    tagline: 'Monitor',
    summary: 'Essential visibility for teams that need monitoring and notifications.',
    coverage: '9 AM–5 PM IST · Weekdays',
    icon: Icons.monitor_heart_outlined,
    iconBackground: PortalColors.planBronzeIcon,
    iconColor: PortalColors.planBronzeIconFg,
    features: [
      'Azure resource & health monitoring',
      'Alert monitoring and notification',
      'Basic availability monitoring',
      'Basic cost monitoring',
      'Backup status monitoring',
      'Basic Azure security alerts',
      'Azure Advisor recommendations',
      'Monthly report and basic dashboard',
    ],
  ),
  PortalPlan(
    name: 'Silver',
    tagline: 'Manage',
    summary: 'Structured operational support with investigation and guided optimization.',
    coverage: '9 AM–8 PM IST · Weekdays',
    featured: true,
    icon: Icons.schedule,
    iconBackground: PortalColors.planSilverIcon,
    iconColor: PortalColors.blue,
    features: [
      'Everything in Bronze',
      'Advanced monitoring and health checks',
      'Alert triage and investigation',
      'Incident logging and coordination',
      'Monthly cost recommendations',
      'Backup failure and DR status checks',
      'Patch assessment',
      'Security guidance and access reviews',
      'Vulnerability reporting and basic automation',
      'Operational dashboard and monthly review',
    ],
  ),
  PortalPlan(
    name: 'Gold',
    tagline: 'Optimize & Secure',
    summary: 'Round-the-clock proactive operations for business-critical Azure environments.',
    coverage: '24×7 coverage',
    icon: Icons.shield_outlined,
    iconBackground: PortalColors.planGoldIcon,
    iconColor: PortalColors.greenDeep,
    features: [
      'Everything in Silver',
      '24×7 proactive monitoring',
      'In-scope incident management and remediation',
      'Continuous FinOps optimization',
      'Recovery validation and DR readiness',
      'Patch scheduling and management',
      'Continuous security monitoring',
      'IAM governance and vulnerability coordination',
      'Commitment optimization and approved automation',
      'Executive dashboard and quarterly reviews',
    ],
  ),
];

const portalComparison = [
  CompareRow('Coverage', '9 AM–5 PM weekdays', '9 AM–8 PM weekdays', '24×7'),
  CompareRow('Monitoring', 'Azure resource monitoring', 'Advanced + health checks', '24×7 proactive'),
  CompareRow('Alerts', 'Monitor & notify', 'Triage & investigate', 'Triage, investigate & remediate'),
  CompareRow('Resource health', '✓ Included', '✓ Included', '✓ Included'),
  CompareRow('Availability monitoring', 'Basic', 'Advanced', 'Proactive'),
  CompareRow('Incident management', 'Notify customer', 'Log & coordinate', 'End-to-end management'),
  CompareRow('Basic cost monitoring', '✓ Included', '✓ Included', '✓ Included'),
  CompareRow('Cost optimization', '—', 'Monthly recommendations', 'Continuous FinOps'),
  CompareRow('Backup monitoring', 'Status monitoring', 'Failure investigation', 'Monitoring + recovery validation'),
  CompareRow('Disaster recovery', '—', 'DR status monitoring', 'Readiness & periodic validation'),
  CompareRow('Patch management', '—', 'Patch assessment', 'Scheduling & management'),
  CompareRow('Security monitoring', 'Basic Azure security alerts', 'Recommendations & guidance', 'Continuous monitoring & in-scope remediation'),
  CompareRow('IAM / RBAC', '—', 'Access review', 'Governance & periodic review'),
  CompareRow('Vulnerability management', '—', 'Vulnerability reporting', 'Tracking & remediation coordination'),
  CompareRow('Azure Advisor', 'Basic recommendations', 'Review & recommendations', 'Optimization implementation'),
  CompareRow('Reservations / Savings Plans', '—', 'Utilization monitoring', 'Optimization recommendations'),
  CompareRow('Automation', '—', 'Basic automation', 'Proactive / approved auto-remediation'),
  CompareRow('Change management', '—', 'Change tracking', 'Planning & execution'),
  CompareRow('Monthly reporting', '✓ Included', '✓ Included', '✓ Included'),
  CompareRow('Service review', 'Monthly report', 'Monthly review', 'Monthly + quarterly review'),
  CompareRow('Dashboard', 'Basic', 'Operational', 'Executive + operational'),
];

const portalSteps = [
  PortalStep('01', 'Assess', 'Review your Azure subscriptions, workloads, operational priorities and current risks.'),
  PortalStep('02', 'Onboard', 'Agree access, alerting, escalation, reporting and change approval processes.'),
  PortalStep('03', 'Operate', 'Deliver monitoring and management activities defined in your selected plan.'),
  PortalStep('04', 'Improve', 'Review cost, incidents, security findings and recommendations with your team.'),
];

const portalContactPoints = [
  ('Right-sized service', 'Choose the level of support that suits your workloads.'),
  ('Clear scope', 'Discuss coverage, service boundaries and response targets.'),
  ('Actionable next steps', 'Identify a practical starting point for cloud operations.'),
];
