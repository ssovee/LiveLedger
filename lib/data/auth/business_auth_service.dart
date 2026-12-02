import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class BusinessAuthException implements Exception {
  const BusinessAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthenticatorAlreadyEnrolledException extends BusinessAuthException {
  const AuthenticatorAlreadyEnrolledException(super.message);
}

class TotpEnrollment {
  const TotpEnrollment({
    required this.mobile,
    required this.secret,
    required this.otpauthUri,
    required this.expiresIn,
    required this.digits,
    required this.period,
  });

  final String mobile;
  final String secret;
  final String otpauthUri;
  final int expiresIn;
  final int digits;
  final int period;
}

class BusinessAuthSession {
  const BusinessAuthSession({
    required this.token,
    required this.tokenType,
    required this.expiresIn,
    required this.expiresAt,
    required this.businessId,
    required this.mobile,
  });

  final String token;
  final String tokenType;
  final int expiresIn;
  final DateTime expiresAt;
  final String businessId;
  final String mobile;
}

class BusinessAuthService {
  BusinessAuthService()
    : _baseUri = Uri.parse(defaultApiBaseUrl),
      _client = http.Client();

  static const _configuredApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get defaultApiBaseUrl {
    if (_configuredApiBaseUrl.isNotEmpty) return _configuredApiBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://127.0.0.1:8080';
  }

  final Uri _baseUri;
  final http.Client _client;

  Future<TotpEnrollment> setup({
    required String mobile,
    required String clientApp,
  }) async {
    final response = await _post('/api/business/auth/totp/setup', {
      'mobile': mobile,
      'client_app': clientApp,
    });
    return TotpEnrollment(
      mobile: _requiredString(response, 'mobile'),
      secret: _requiredString(response, 'secret'),
      otpauthUri: _requiredString(response, 'otpauth_uri'),
      expiresIn: _requiredInt(response, 'expires_in'),
      digits: _requiredInt(response, 'digits'),
      period: _requiredInt(response, 'period'),
    );
  }

  Future<BusinessAuthSession> verify({
    required String mobile,
    required String clientApp,
    required String code,
  }) async {
    final response = await _post('/api/business/auth/verify', {
      'mobile': mobile,
      'client_app': clientApp,
      'code': code,
    });
    final business = response['business'];
    if (business is! Map<String, dynamic>) {
      throw const BusinessAuthException(
        'The server returned an invalid business account.',
      );
    }
    final expiresIn = _requiredInt(response, 'expires_in');
    return BusinessAuthSession(
      token: _requiredString(response, 'token'),
      tokenType: _requiredString(response, 'token_type'),
      expiresIn: expiresIn,
      expiresAt: DateTime.now().toUtc().add(Duration(seconds: expiresIn)),
      businessId: _requiredString(business, 'id'),
      mobile: _requiredString(business, 'mobile'),
    );
  }

  void close() => _client.close();

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, Object> body,
  ) async {
    late final http.Response response;
    try {
      response = await _client.post(
        _baseUri.resolve(path),
        headers: const {'content-type': 'application/json'},
        body: jsonEncode(body),
      );
    } on http.ClientException {
      throw BusinessAuthException(
        'Unable to reach the authentication service at $_baseUri.',
      );
    }

    final decoded = _decodeResponse(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded['error'];
      if (message is String &&
          message.toLowerCase().contains('authenticator is already enrolled')) {
        throw AuthenticatorAlreadyEnrolledException(message);
      }
      throw BusinessAuthException(
        message is String && message.isNotEmpty
            ? message
            : 'Authentication request failed (${response.statusCode}).',
      );
    }
    return decoded;
  }

  Map<String, dynamic> _decodeResponse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      throw const BusinessAuthException(
        'The authentication service returned an invalid response.',
      );
    }
    throw const BusinessAuthException(
      'The authentication service returned an invalid response.',
    );
  }

  String _requiredString(Map<String, dynamic> values, String key) {
    final value = values[key];
    if (value is String && value.isNotEmpty) return value;
    throw BusinessAuthException(
      'The authentication service response is missing "$key".',
    );
  }

  int _requiredInt(Map<String, dynamic> values, String key) {
    final value = values[key];
    if (value is int) return value;
    throw BusinessAuthException(
      'The authentication service response is missing "$key".',
    );
  }
}
