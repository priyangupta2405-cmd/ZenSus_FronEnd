import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/auth_response.dart';
import '../models/user.dart';

class AuthService {
  static List<String>? _subscriptionNameCache;

  static List<String>? get cachedSubscriptionNames {
    final cached = _subscriptionNameCache;
    if (cached == null || cached.isEmpty) {
      return null;
    }
    return List<String>.unmodifiable(cached);
  }

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8080';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://127.0.0.1:8080';
  }

  Future<AuthResponse> login({
    required String emailId,
    required String password,
  }) {
    return _post('/auth/login', {
      'emailId': emailId.trim(),
      'password': password,
    });
  }

  Future<SubscriptionNames> subscriptionNames() async {
    final cached = cachedSubscriptionNames;
    if (cached != null) {
      return SubscriptionNames(success: true, message: '', names: cached);
    }
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/subscriptions'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 8));
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final rawNames = decoded['names'];
        final names = rawNames is List
            ? rawNames
                  .map((name) => name.toString())
                  .where((name) => name.isNotEmpty)
                  .toList()
            : <String>[];
        if (decoded['success'] == true && names.isNotEmpty) {
          _subscriptionNameCache = names;
          return SubscriptionNames(success: true, message: '', names: names);
        }
        return SubscriptionNames(
          success: false,
          message: names.isEmpty
              ? 'No services are available'
              : 'Unexpected server response',
          names: names,
        );
      }
      return const SubscriptionNames(
        success: false,
        message: 'Unexpected server response',
        names: [],
      );
    } catch (_) {
      return const SubscriptionNames(
        success: false,
        message: 'Unable to load services. Confirm the backend is running.',
        names: [],
      );
    }
  }

  Future<AuthResponse> signup({
    required String username,
    required String emailId,
    required String password,
    required String confirmPassword,
    required String userType,
    required String serviceOfInterest,
    String? organizationName,
    String? employeeId,
  }) {
    final body = <String, dynamic>{
      'username': username.trim(),
      'emailId': emailId.trim(),
      'password': password,
      'confirmPassword': confirmPassword,
      'userType': userType,
      'serviceOfInterest': serviceOfInterest,
    };
    if (organizationName != null && organizationName.trim().isNotEmpty) {
      body['organizationName'] = organizationName.trim();
    }
    if (employeeId != null && employeeId.trim().isNotEmpty) {
      body['employeeId'] = employeeId.trim();
    }
    return _post('/auth/signup', body);
  }

  Future<AuthResponse> verifyEmail({
    required String emailId,
    required String code,
  }) {
    return _post('/auth/verify-email', {
      'emailId': emailId.trim(),
      'code': code.trim(),
    });
  }

  Future<AuthResponse> resendCode({required String emailId}) {
    return _post('/auth/resend-code', {'emailId': emailId.trim()});
  }

  Future<AuthResponse> forgotPassword({required String emailId}) {
    return _post('/auth/forgot-password', {'emailId': emailId.trim()});
  }

  Future<AuthResponse> resetPassword({
    required String emailId,
    required String code,
    required String password,
    required String confirmPassword,
  }) {
    return _post('/auth/reset-password', {
      'emailId': emailId.trim(),
      'code': code.trim(),
      'password': password,
      'confirmPassword': confirmPassword,
    });
  }

  Future<AuthResponse> resendResetCode({required String emailId}) {
    return _post('/auth/resend-reset-code', {'emailId': emailId.trim()});
  }

  Future<AuthResponse> google({required String idToken}) {
    return _post('/auth/google', {'idToken': idToken});
  }

  Future<AuthResponse> logout({required String emailId}) {
    return _post('/auth/logout', {'emailId': emailId.trim()});
  }

  Future<AuthResponse> inviteMember({
    required int organizationId,
    required String email,
    required String invitedByEmail,
    String role = 'member',
  }) {
    return _post('/orgs/invites', {
      'organizationId': organizationId,
      'email': email.trim(),
      'invitedByEmail': invitedByEmail.trim(),
      'role': role,
    });
  }

  Future<AuthResponse> acceptInvite({
    required String email,
    required String code,
    String? username,
    String? password,
    String? confirmPassword,
    String? employeeId,
  }) {
    final body = <String, dynamic>{'email': email.trim(), 'code': code.trim()};
    if (username != null && username.trim().isNotEmpty) {
      body['username'] = username.trim();
    }
    if (password != null && password.isNotEmpty) {
      body['password'] = password;
    }
    if (confirmPassword != null && confirmPassword.isNotEmpty) {
      body['confirmPassword'] = confirmPassword;
    }
    if (employeeId != null && employeeId.trim().isNotEmpty) {
      body['employeeId'] = employeeId.trim();
    }
    return _post('/orgs/invites/accept', body);
  }

  Future<AuthResponse> createProject({
    required int organizationId,
    required String requestedByEmail,
    required String name,
    String? description,
  }) {
    return _post('/orgs/projects', {
      'organizationId': organizationId,
      'requestedByEmail': requestedByEmail.trim(),
      'name': name.trim(),
      if (description != null && description.trim().isNotEmpty)
        'description': description.trim(),
    });
  }

  Future<AuthResponse> assignProjectAccess({
    required int projectId,
    required String requestedByEmail,
    required String memberEmail,
    String role = 'member',
    String permission = 'view',
  }) {
    return _post('/orgs/projects/access', {
      'projectId': projectId,
      'requestedByEmail': requestedByEmail.trim(),
      'memberEmail': memberEmail.trim(),
      'role': role,
      'permission': permission,
    });
  }

  Future<OrgListResult> listMembers({
    required int organizationId,
    required String email,
  }) async {
    return _getOrgList(
      '/orgs/$organizationId/members?email=${Uri.encodeQueryComponent(email.trim())}',
    );
  }

  Future<OrgListResult> listProjects({
    required int organizationId,
    required String email,
  }) async {
    return _getOrgList(
      '/orgs/$organizationId/projects?email=${Uri.encodeQueryComponent(email.trim())}',
    );
  }

  Future<AzureSubscriptionsResult> fetchGraphOrganization({
    required String email,
    required int organizationId,
    required String accessToken,
  }) {
    return _postGraphOrganization(
      email: email,
      organizationId: organizationId,
      accessToken: accessToken,
    );
  }

  Future<AzureSubscriptionsResult> _postGraphOrganization({
    required String email,
    required int organizationId,
    String? accessToken,
    bool useStoredCredentials = false,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/orgs/azure/organization'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'email': email.trim(),
              'organizationId': organizationId,
              if (accessToken != null && accessToken.isNotEmpty)
                'accessToken': accessToken,
              'useStoredCredentials': useStoredCredentials,
            }),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return AzureSubscriptionsResult(
          success: false,
          message: 'Server error (HTTP ${response.statusCode})',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return AzureSubscriptionsResult.fromJson(decoded);
      }
      return const AzureSubscriptionsResult(
        success: false,
        message: 'Unexpected server response',
      );
    } catch (_) {
      return const AzureSubscriptionsResult(
        success: false,
        message: 'Unable to reach server. Confirm the backend is running.',
      );
    }
  }

  Future<AzureSubscriptionsResult> fetchAzureSubscriptions({
    required String email,
    required int organizationId,
    String? accessToken,
    bool useStoredCredentials = false,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/orgs/azure/subscriptions'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'email': email.trim(),
              'organizationId': organizationId,
              if (!useStoredCredentials &&
                  accessToken != null &&
                  accessToken.isNotEmpty)
                'accessToken': accessToken,
              'useStoredCredentials': useStoredCredentials,
            }),
          )
          .timeout(const Duration(seconds: 60));
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return AzureSubscriptionsResult.fromJson(decoded);
      }
      return const AzureSubscriptionsResult(
        success: false,
        message: 'Unexpected server response',
      );
    } catch (_) {
      return const AzureSubscriptionsResult(
        success: false,
        message: 'Unable to reach server. Confirm the backend is running.',
      );
    }
  }

  Future<CostGuardReportResult> fetchCostGuardReport({
    required int organizationId,
    required String email,
    required String subscriptionId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/reports/cost-guard').replace(
      queryParameters: {
        'organizationId': organizationId.toString(),
        'email': email.trim(),
        'subscriptionId': subscriptionId,
      },
    );
    try {
      final response = await http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 45));
      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = response.body;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = decoded is Map<String, dynamic>
            ? decoded['message']?.toString() ?? decoded['detail']?.toString()
            : null;
        return CostGuardReportResult(
          success: false,
          message: message?.isNotEmpty == true
              ? message!
              : 'Cost report request failed (HTTP ${response.statusCode}).',
        );
      }

      if (decoded is Map<String, dynamic>) {
        final successful = decoded['success'] != false;
        final message = decoded['message']?.toString() ?? '';
        dynamic report = decoded;
        for (final key in const ['data', 'report', 'result']) {
          final nested = decoded[key];
          if (nested is Map || nested is List) {
            report = nested;
            break;
          }
        }
        return CostGuardReportResult(
          success: successful,
          message: message,
          data: report,
        );
      }
      if (decoded is List) {
        return CostGuardReportResult(success: true, data: decoded);
      }
      return const CostGuardReportResult(
        success: false,
        message: 'The cost report response was not valid JSON data.',
      );
    } catch (error) {
      return CostGuardReportResult(
        success: false,
        message: 'Unable to load the cost report: $error',
      );
    }
  }

  Future<CostGuardReportResult> syncCostGuardReport({
    required int organizationId,
    required String email,
    required String subscriptionId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/reports/cost-guard/sync').replace(
      queryParameters: {
        'organizationId': organizationId.toString(),
        'email': email.trim(),
        'subscriptionId': subscriptionId,
      },
    );
    try {
      final response = await http
          .post(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 120));
      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = response.body;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = decoded is Map<String, dynamic>
            ? decoded['message']?.toString() ?? decoded['detail']?.toString()
            : null;
        return CostGuardReportResult(
          success: false,
          message: message?.isNotEmpty == true
              ? message!
              : 'Cost report sync failed (HTTP ${response.statusCode}).',
        );
      }

      if (decoded is Map<String, dynamic>) {
        dynamic report = decoded;
        for (final key in const ['data', 'report', 'result']) {
          final nested = decoded[key];
          if (nested is Map || nested is List) {
            report = nested;
            break;
          }
        }
        return CostGuardReportResult(
          success: decoded['success'] != false,
          message: decoded['message']?.toString() ?? '',
          data: report,
        );
      }
      return const CostGuardReportResult(
        success: false,
        message: 'The cost report sync response was not valid JSON data.',
      );
    } catch (error) {
      return CostGuardReportResult(
        success: false,
        message: 'Unable to sync the cost report: $error',
      );
    }
  }

  Future<CostGuardReportResult> syncAndFetchCostGuardReport({
    required int organizationId,
    required String email,
    required String subscriptionId,
  }) async {
    final syncResult = await syncCostGuardReport(
      organizationId: organizationId,
      email: email,
      subscriptionId: subscriptionId,
    );
    if (!syncResult.success) return syncResult;

    return fetchCostGuardReport(
      organizationId: organizationId,
      email: email,
      subscriptionId: subscriptionId,
    );
  }

  Future<AzureTestConnectionResult> testAzureConnection({
    required String email,
    required int organizationId,
    bool useStoredCredentials = false,
    String? tenantId,
    String? clientId,
    String? clientSecret,
  }) async {
    try {
      final body = <String, dynamic>{
        'email': email.trim(),
        'organizationId': organizationId,
        'useStoredCredentials': useStoredCredentials,
      };
      if (!useStoredCredentials) {
        body['tenantId'] = tenantId?.trim() ?? '';
        body['clientId'] = clientId?.trim() ?? '';
        body['clientSecret'] = clientSecret ?? '';
      }
      final response = await http
          .post(
            Uri.parse('$baseUrl/orgs/azure/test-connection'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 60));
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return AzureTestConnectionResult.fromJson(decoded);
      }
      return const AzureTestConnectionResult(
        success: false,
        message: 'Unexpected server response',
      );
    } catch (_) {
      return const AzureTestConnectionResult(
        success: false,
        message: 'Unable to reach server. Confirm the backend is running.',
      );
    }
  }

  Future<OrgListResult> _getOrgList(String path) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl$path'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 30));
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final members = <OrganizationMember>[];
        final projects = <ProjectAccess>[];
        final rawMembers = decoded['members'];
        if (rawMembers is List) {
          for (final item in rawMembers) {
            if (item is Map<String, dynamic>) {
              members.add(OrganizationMember.fromJson(item));
            }
          }
        }
        final rawProjects = decoded['projects'];
        if (rawProjects is List) {
          for (final item in rawProjects) {
            if (item is Map<String, dynamic>) {
              projects.add(ProjectAccess.fromJson(item));
            }
          }
        }
        return OrgListResult(
          success: decoded['success'] == true,
          message: decoded['message']?.toString() ?? '',
          members: members,
          projects: projects,
        );
      }
      return const OrgListResult(
        success: false,
        message: 'Unexpected server response',
      );
    } catch (_) {
      return const OrgListResult(
        success: false,
        message: 'Unable to reach server. Confirm the backend is running.',
      );
    }
  }

  Future<AuthResponse> _post(String path, Map<String, dynamic> body) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return AuthResponse.fromJson(decoded);
      }
      return const AuthResponse(
        success: false,
        message: 'Unexpected server response',
      );
    } catch (_) {
      return const AuthResponse(
        success: false,
        message: 'Unable to reach server. Confirm the backend is running.',
      );
    }
  }
}

class SubscriptionNames {
  final bool success;
  final String message;
  final List<String> names;

  const SubscriptionNames({
    required this.success,
    required this.message,
    required this.names,
  });
}

class OrgListResult {
  final bool success;
  final String message;
  final List<OrganizationMember> members;
  final List<ProjectAccess> projects;

  const OrgListResult({
    required this.success,
    required this.message,
    this.members = const [],
    this.projects = const [],
  });
}

class AzureSubscriptionsResult {
  final bool success;
  final String message;
  final String resultJson;
  final List<AzureSubscription> subscriptions;

  const AzureSubscriptionsResult({
    required this.success,
    required this.message,
    this.resultJson = '',
    this.subscriptions = const [],
  });

  factory AzureSubscriptionsResult.fromJson(Map<String, dynamic> json) {
    final resultJson = _coerceResultJson(json['resultJson']);
    return AzureSubscriptionsResult(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      resultJson: resultJson,
      subscriptions: _parseSubscriptions(resultJson),
    );
  }

  static String _coerceResultJson(dynamic raw) {
    if (raw == null) {
      return '';
    }
    if (raw is String) {
      return raw;
    }
    return jsonEncode(raw);
  }

  static List<AzureSubscription> _parseSubscriptions(String raw) {
    if (raw.trim().isEmpty) return const [];
    dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      return const [];
    }
    final found = <String, AzureSubscription>{};

    void visit(dynamic value) {
      if (value is List) {
        for (final item in value) {
          visit(item);
        }
      } else if (value is Map) {
        final map = Map<String, dynamic>.from(value);
        final id = (map['subscriptionId'] ?? map['id'] ?? '').toString().trim();
        final name =
            (map['displayName'] ?? map['subscriptionName'] ?? map['name'] ?? id)
                .toString()
                .trim();
        if (id.isNotEmpty) {
          found[id] = AzureSubscription(id: id, name: name);
        }
        for (final child in map.values) {
          if (child is Map || child is List) visit(child);
        }
      }
    }

    visit(decoded);
    return found.values.toList(growable: false);
  }
}

class AzureSubscription {
  final String id;
  final String name;

  const AzureSubscription({required this.id, required this.name});
}

class CostGuardReportResult {
  final bool success;
  final String message;
  final dynamic data;

  const CostGuardReportResult({
    required this.success,
    this.message = '',
    this.data,
  });
}

class AzureTestConnectionResult {
  final bool success;
  final String message;
  final String accessToken;
  final User? user;

  const AzureTestConnectionResult({
    required this.success,
    required this.message,
    this.accessToken = '',
    this.user,
  });

  factory AzureTestConnectionResult.fromJson(Map<String, dynamic> json) {
    return AzureTestConnectionResult(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      accessToken: json['accessToken']?.toString() ?? '',
      user: json['user'] is Map<String, dynamic>
          ? User.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }
}
