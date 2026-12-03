import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:live_ledger/data/api/tally_data_service.dart';

void main() {
  group('TallyDataService', () {
    test('reads a page of Tally rows with the requested query', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.origin, 'https://api.example.test');
        expect(request.url.path, '/api/business/data/mst_ledger');
        expect(request.url.queryParameters, {
          'page': '2',
          'limit': '10',
          'company_id': '454d7fb1-bd2f-45de-a6e8-9868ca066ee2',
        });
        return http.Response(
          jsonEncode({
            'data_type': 'mst_ledger',
            'items': [
              {
                'external_id': 'voucher-1',
                'data': {'voucher_number': 'INV-1', 'amount': 1200},
              },
            ],
            'total': 11,
            'page': 2,
            'limit': 10,
          }),
          200,
        );
      });
      final service = TallyDataService(
        client: client,
        baseUri: Uri.parse('https://api.example.test'),
      );

      final result = await service.readTable(
        dataType: 'mst_ledger',
        page: 2,
        limit: 10,
        companyId: '454d7fb1-bd2f-45de-a6e8-9868ca066ee2',
      );

      expect(result.dataType, 'mst_ledger');
      expect(result.total, 11);
      expect(result.items.single.externalId, 'voucher-1');
      expect(result.items.single.data['voucher_number'], 'INV-1');
      expect(
        jsonDecode(result.responseJson),
        containsPair('data_type', 'mst_ledger'),
      );
    });

    test('surfaces the API error response', () async {
      final client = MockClient(
        (_) async =>
            http.Response(jsonEncode({'error': 'Not authorized'}), 403),
      );
      final service = TallyDataService(
        client: client,
        baseUri: Uri.parse('https://api.example.test'),
      );

      await expectLater(
        service.readTable(dataType: 'mst_ledger'),
        throwsA(
          isA<TallyDataException>().having(
            (error) => error.message,
            'message',
            'Not authorized',
          ),
        ),
      );
    });
  });
}
