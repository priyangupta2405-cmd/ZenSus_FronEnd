import 'package:flutter/material.dart';

import '../models/user.dart';
import '../screens/azure_deep_scan_connection_page.dart';
import '../screens/subscription_ended_page.dart';

/// Chooses the first screen after a successful sign-in (before the welcome/dashboard hub).
Widget buildPostLoginPage(User user, String loginMessage) {
  if (loginMessage == 'Your subscription has ended') {
    return SubscriptionEndedPage(user: user);
  }
  final membership = user.primaryMembership;
  final configured = membership?.azureConfigured ?? false;
  return AzureDeepScanConnectionPage(
    user: user,
    autoTestStoredCredentials: configured,
  );
}