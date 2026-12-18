class SubscriptionSummary {
  final String planCode;
  final String planName;
  final String status;
  final String startedAt;
  final String endedAt;
  final int seatsAssigned;
  final int seatsUsed;

  const SubscriptionSummary({
    this.planCode = '',
    this.planName = '',
    this.status = '',
    this.startedAt = '',
    this.endedAt = '',
    this.seatsAssigned = 0,
    this.seatsUsed = 0,
  });

  factory SubscriptionSummary.fromJson(Map<String, dynamic> json) {
    return SubscriptionSummary(
      planCode: json['planCode']?.toString() ?? '',
      planName: json['planName']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      startedAt: json['startedAt']?.toString() ?? '',
      endedAt: json['endedAt']?.toString() ?? '',
      seatsAssigned: _asInt(json['seatsAssigned']),
      seatsUsed: _asInt(json['seatsUsed']),
    );
  }
}

class ProjectAccess {
  final int projectId;
  final int organizationId;
  final String organizationName;
  final String name;
  final String description;
  final String permission;
  final String role;

  const ProjectAccess({
    required this.projectId,
    required this.organizationId,
    this.organizationName = '',
    required this.name,
    this.description = '',
    this.permission = 'view',
    this.role = 'member',
  });

  factory ProjectAccess.fromJson(Map<String, dynamic> json) {
    return ProjectAccess(
      projectId: _asInt(json['projectId']),
      organizationId: _asInt(json['organizationId']),
      organizationName: json['organizationName']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      permission: json['permission']?.toString() ?? 'view',
      role: json['role']?.toString() ?? 'member',
    );
  }
}

class OrganizationMembership {
  final int organizationId;
  final String organizationName;
  final String role;
  final String status;
  final String employeeId;
  final String? tenantId;
  final String? clientId;
  final bool azureConfigured;
  final SubscriptionSummary? subscription;
  final List<ProjectAccess> projects;

  const OrganizationMembership({
    required this.organizationId,
    required this.organizationName,
    this.role = 'member',
    this.status = 'active',
    this.employeeId = '',
    this.tenantId,
    this.clientId,
    this.azureConfigured = false,
    this.subscription,
    this.projects = const [],
  });

  factory OrganizationMembership.fromJson(Map<String, dynamic> json) {
    final projects = <ProjectAccess>[];
    final rawProjects = json['projects'];
    if (rawProjects is List) {
      for (final item in rawProjects) {
        if (item is Map<String, dynamic>) {
          projects.add(ProjectAccess.fromJson(item));
        }
      }
    }
    final subscription = json['subscription'];
    return OrganizationMembership(
      organizationId: _asInt(json['organizationId']),
      organizationName: json['organizationName']?.toString() ?? '',
      role: json['role']?.toString() ?? 'member',
      status: json['status']?.toString() ?? 'active',
      employeeId: json['employeeId']?.toString() ?? '',
      tenantId: json['tenantId']?.toString(),
      clientId: json['clientId']?.toString(),
      azureConfigured: json['azureConfigured'] == true,
      subscription: subscription is Map<String, dynamic>
          ? SubscriptionSummary.fromJson(subscription)
          : null,
      projects: projects,
    );
  }

  bool get canManage => role == 'owner' || role == 'admin';
}

class OrganizationMember {
  final int userId;
  final String username;
  final String emailId;
  final String role;
  final String status;
  final String employeeId;
  final String? tenantId;
  final String? clientId;

  const OrganizationMember({
    required this.userId,
    required this.username,
    required this.emailId,
    this.role = 'member',
    this.status = 'active',
    this.employeeId = '',
    this.tenantId,
    this.clientId,
  });

  factory OrganizationMember.fromJson(Map<String, dynamic> json) {
    return OrganizationMember(
      userId: _asInt(json['userId']),
      username: json['username']?.toString() ?? '',
      emailId: json['emailId']?.toString() ?? '',
      role: json['role']?.toString() ?? 'member',
      status: json['status']?.toString() ?? 'active',
      employeeId: json['employeeId']?.toString() ?? '',
      tenantId: json['tenantId']?.toString(),
      clientId: json['clientId']?.toString(),
    );
  }
}

class User {
  final String username;
  final String emailId;
  final String userType;
  final String serviceOfInterest;
  final String createdAt;
  final String updatedAt;
  final String subscriptionType;
  final String subscriptionCreatedAt;
  final String subscriptionUpdatedAt;
  final String subscriptionEndAt;
  final bool isAdmin;
  final int? primaryOrganizationId;
  final String primaryOrganizationName;
  final String primaryRole;
  final List<OrganizationMembership> memberships;

  const User({
    required this.username,
    required this.emailId,
    required this.userType,
    this.serviceOfInterest = '',
    this.createdAt = '',
    this.updatedAt = '',
    this.subscriptionType = '',
    this.subscriptionCreatedAt = '',
    this.subscriptionUpdatedAt = '',
    this.subscriptionEndAt = '',
    required this.isAdmin,
    this.primaryOrganizationId,
    this.primaryOrganizationName = '',
    this.primaryRole = '',
    this.memberships = const [],
  });

  OrganizationMembership? get primaryMembership {
    if (memberships.isEmpty) {
      return null;
    }
    if (primaryOrganizationId != null) {
      for (final membership in memberships) {
        if (membership.organizationId == primaryOrganizationId) {
          return membership;
        }
      }
    }
    return memberships.first;
  }

  factory User.fromJson(Map<String, dynamic> json) {
    final memberships = <OrganizationMembership>[];
    final rawMemberships = json['memberships'];
    if (rawMemberships is List) {
      for (final item in rawMemberships) {
        if (item is Map<String, dynamic>) {
          memberships.add(OrganizationMembership.fromJson(item));
        }
      }
    }
    return User(
      username: json['username']?.toString() ?? '',
      emailId: json['emailId']?.toString() ?? '',
      userType: json['userType']?.toString() ?? '',
      serviceOfInterest: json['serviceOfInterest']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
      subscriptionType: json['subscriptionType']?.toString() ?? '',
      subscriptionCreatedAt: json['subscriptionCreatedAt']?.toString() ?? '',
      subscriptionUpdatedAt: json['subscriptionUpdatedAt']?.toString() ?? '',
      subscriptionEndAt: json['subscriptionEndAt']?.toString() ?? '',
      isAdmin: json['isAdmin'] == true,
      primaryOrganizationId: json['primaryOrganizationId'] == null
          ? null
          : _asInt(json['primaryOrganizationId']),
      primaryOrganizationName: json['primaryOrganizationName']?.toString() ?? '',
      primaryRole: json['primaryRole']?.toString() ?? '',
      memberships: memberships,
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) {
    return value;
  }
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
