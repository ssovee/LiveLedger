import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:live_ledger/data/auth/business_auth_service.dart';

void main() {
  group('BusinessAuthService.verify', () {
    test(
      'posts the authenticator code and returns the business session',
      () async {
        final client = MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/business/auth/verify');
          expect(request.headers['content-type'], 'application/json');
          expect(jsonDecode(request.body), {
            'mobile': '+911234567890',
            'client_app': 'liveledger',
            'code': '123456',
          });
          return http.Response(
            jsonEncode({
              'token': 'session-token',
              'token_type': 'Bearer',
              'expires_in': 3600,
              'business': {'id': 'business-1', 'mobile': '+911234567890'},
            }),
            200,
          );
        });
        final service = BusinessAuthService(
          client: client,
          baseUri: Uri.parse('https://api.example.test'),
        );
        addTearDown(service.close);

        final session = await service.verify(
          mobile: '+911234567890',
          clientApp: 'liveledger',
          code: '123456',
        );

        expect(session.token, 'session-token');
        expect(session.tokenType, 'Bearer');
        expect(session.expiresIn, 3600);
        expect(session.businessId, 'business-1');
        expect(session.mobile, '+911234567890');
      },
    );

    test('surfaces the verify API error response', () async {
      final client = MockClient(
        (_) async => http.Response(jsonEncode({'error': 'Invalid code'}), 401),
      );
      final service = BusinessAuthService(
        client: client,
        baseUri: Uri.parse('https://api.example.test'),
      );
      addTearDown(service.close);

      await expectLater(
        service.verify(
          mobile: '+911234567890',
          clientApp: 'liveledger',
          code: '000000',
        ),
        throwsA(
          isA<BusinessAuthException>().having(
            (error) => error.message,
            'message',
            'Invalid code',
          ),
        ),
      );
    });
  });
}
