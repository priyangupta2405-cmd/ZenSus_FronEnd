import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zensus_frontend/models/user.dart';
import 'package:zensus_frontend/services/auth_service.dart';
import 'package:zensus_frontend/screens/azure_subscriptions_dashboard_page.dart';

void main() {
  test(
    'Cost Guard refresh syncs Azure before fetching the Mongo report',
    () async {
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (request.method == 'POST') {
          return http.Response('{"status":"VALIDATED"}', 200);
        }
        return http.Response('{"status":"VALIDATED"}', 200);
      });

      final result = await http.runWithClient(
        () => AuthService().syncAndFetchCostGuardReport(
          organizationId: 1,
          email: 'admin@example.com',
          subscriptionId: '6cdaa9a1-075f-49f8-b43c-4800a909f13a',
        ),
        () => client,
      );

      expect(result.success, isTrue);
      expect(requests.map((request) => request.method), ['POST', 'GET']);
      expect(requests[0].url.path, '/api/reports/cost-guard/sync');
      expect(requests[1].url.path, '/api/reports/cost-guard');
      for (final request in requests) {
        expect(request.url.queryParameters['organizationId'], '1');
        expect(request.url.queryParameters['email'], 'admin@example.com');
        expect(
          request.url.queryParameters['subscriptionId'],
          '6cdaa9a1-075f-49f8-b43c-4800a909f13a',
        );
      }
      expect((result.data as Map)['status'], 'VALIDATED');
    },
  );

  test('Azure subscriptions API response populates dropdown entries', () {
    final result = AzureSubscriptionsResult.fromJson({
      'success': true,
      'resultJson':
          '{"value":[{"subscriptionId":"sub-123","displayName":"Production"}]}',
    });

    expect(result.success, isTrue);
    expect(result.subscriptions, hasLength(1));
    expect(result.subscriptions.single.id, 'sub-123');
    expect(result.subscriptions.single.name, 'Production');
  });

  test(
    'Azure subscriptions request uses stored credentials for Management token',
    () async {
      http.Request? capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          '{"success":true,"resultJson":"{\\"value\\":[]}"}',
          200,
        );
      });

      await http.runWithClient(
        () => AuthService().fetchAzureSubscriptions(
          email: 'admin@example.com',
          organizationId: 12,
          useStoredCredentials: true,
        ),
        () => client,
      );

      expect(capturedRequest, isNotNull);
      final body = jsonDecode(capturedRequest!.body) as Map<String, dynamic>;
      expect(body['useStoredCredentials'], isTrue);
      expect(body.containsKey('accessToken'), isFalse);
      expect(body['organizationId'], 12);
    },
  );

  testWidgets(
    'subscription dropdown displays and returns API subscription IDs',
    (tester) async {
      String? selectedId;
      const subscriptions = [
        AzureSubscription(id: 'sub-123', name: 'Production'),
        AzureSubscription(id: 'sub-456', name: 'Development'),
      ];

      await tester.binding.setSurfaceSize(const Size(1280, 900));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: TenantHeaderBar(
                organization: null,
                tenantId: 'tenant-1',
                activeMenu: 'Cost / FinOps',
                onSignOut: () {},
                subscriptions: subscriptions,
                selectedSubscriptionId: 'sub-123',
                onSubscriptionChanged: (id) => selectedId = id,
                onRefresh: () async {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Production'), findsOneWidget);
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Development').last);
      await tester.pumpAndSettle();

      expect(selectedId, 'sub-456');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('organization JSON page shows header and tenant display name', (
    tester,
  ) async {
    const sampleJson = '''
{
  "value": [
    {
      "displayName": "TNW OPTIMAL INNOVATION LLC SPC",
      "countryLetterCode": "IN",
      "verifiedDomains": [
        { "name": "contoso.onmicrosoft.com", "isDefault": true }
      ],
      "street": "Rd",
      "city": "Srinivas Colony",
      "state": "Karnataka"
    }
  ]
}
''';

    const user = User(
      username: 'Priya Gupta',
      emailId: 'priya@example.com',
      userType: 'customer',
      isAdmin: false,
      primaryRole: 'owner',
    );

    await tester.binding.setSurfaceSize(const Size(1280, 900));
    await tester.pumpWidget(
      const MaterialApp(
        home: AzureSubscriptionsDashboardPage(
          user: user,
          resultJson: sampleJson,
          statusMessage: 'Organization loaded from Microsoft Graph.',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Priya Gupta'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    expect(find.text('Microsoft Graph organization'), findsOneWidget);
    expect(
      find.text('Organization loaded from Microsoft Graph.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('TNW OPTIMAL INNOVATION LLC SPC'),
      findsOneWidget,
    );
  });

  testWidgets('dashboard lays out at wide desktop size without layout errors', (
    tester,
  ) async {
    const sampleJson = '''
{
  "value": [
    {
      "displayName": "TNW OPTIMAL INNOVATION LLC SPC",
      "countryLetterCode": "IN",
      "verifiedDomains": [
        { "name": "contoso.onmicrosoft.com", "isDefault": true }
      ]
    }
  ]
}
''';

    const user = User(
      username: 'Priya Gupta',
      emailId: 'priya@example.com',
      userType: 'customer',
      isAdmin: false,
      primaryRole: 'owner',
    );

    await tester.binding.setSurfaceSize(const Size(1536, 800));
    await tester.pumpWidget(
      const MaterialApp(
        home: AzureSubscriptionsDashboardPage(
          user: user,
          resultJson: sampleJson,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Microsoft Graph organization'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('header refresh invokes the report sync callback', (
    tester,
  ) async {
    var syncCalled = false;
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: TenantHeaderBar(
              organization: null,
              tenantId: 'tenant-1',
              activeMenu: 'Cost / FinOps',
              onSignOut: () {},
              subscriptions: const [],
              selectedSubscriptionId: null,
              onSubscriptionChanged: (_) {},
              onRefresh: () async {
                syncCalled = true;
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();

    expect(syncCalled, isTrue);
    expect(tester.takeException(), isNull);
  });
}
