import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zensus_frontend/models/user.dart';
import 'package:zensus_frontend/screens/azure_subscriptions_dashboard_page.dart';

void main() {
  testWidgets('organization JSON page shows header and tenant display name', (tester) async {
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
    expect(find.text('Organization loaded from Microsoft Graph.'), findsOneWidget);
    expect(find.textContaining('TNW OPTIMAL INNOVATION LLC SPC'), findsOneWidget);
  });

  testWidgets('dashboard lays out at wide desktop size without layout errors', (tester) async {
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
}