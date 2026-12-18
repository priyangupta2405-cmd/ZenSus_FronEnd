import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/auth_response.dart';
import 'auth_service.dart';

class EnquiryService {
  Future<AuthResponse> submit({
    required String fullName,
    required String email,
    required String serviceOfInterest,
    String? company,
    String? phone,
    String? message,
    String? submittedBy,
  }) async {
    final body = <String, dynamic>{
      'fullName': fullName.trim(),
      'email': email.trim(),
      'serviceOfInterest': serviceOfInterest,
    };
    if (company != null && company.trim().isNotEmpty) {
      body['company'] = company.trim();
    }
    if (phone != null && phone.trim().isNotEmpty) {
      body['phone'] = phone.trim();
    }
    if (message != null && message.trim().isNotEmpty) {
      body['message'] = message.trim();
    }
    if (submittedBy != null && submittedBy.trim().isNotEmpty) {
      body['submittedBy'] = submittedBy.trim();
    }

    try {
      final response = await http
          .post(
            Uri.parse('${AuthService.baseUrl}/enquiries'),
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
      return const AuthResponse(success: false, message: 'Unexpected server response');
    } catch (_) {
      return const AuthResponse(
        success: false,
        message: 'Unable to reach server. Confirm the backend is running.',
      );
    }
  }
}
