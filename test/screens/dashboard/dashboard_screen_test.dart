import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:live_ledger/data/api/tally_data_service.dart';
import 'package:live_ledger/data/demo_store.dart';
import 'package:live_ledger/screens/dashboard/dashboard_screen.dart';

void main() {
  testWidgets('shows the latest API JSON in a bounded scrollbox', (
    tester,
  ) async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/business/data/mst_ledger');
      expect(
        request.url.queryParameters['company_id'],
        '454d7fb1-bd2f-45de-a6e8-9868ca066ee2',
      );
      return http.Response(
        jsonEncode({
          'data_type': 'mst_ledger',
          'items': [
            {
              'external_id': 'ledger-test',
              'data': {'name': 'Cash'},
            },
          ],
          'total': 1,
          'page': 1,
          'limit': 5,
        }),
        200,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DashboardScreen(
            store: DemoStore(),
            onNavigate: (_) {},
            tallyDataService: TallyDataService(
              client: client,
              baseUri: Uri.parse('https://api.example.test'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final jsonScrollbox = find.byKey(const Key('tally-json-scrollbox'));
    await tester.scrollUntilVisible(
      jsonScrollbox,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Tally ledger data'), findsOneWidget);
    expect(find.text('Latest API response · JSON'), findsOneWidget);
    expect(tester.getSize(jsonScrollbox).height, lessThan(220));
    final jsonText = tester.widget<SelectableText>(
      find.descendant(of: jsonScrollbox, matching: find.byType(SelectableText)),
    );
    expect(jsonText.data, contains('"external_id": "ledger-test"'));
  });
}
