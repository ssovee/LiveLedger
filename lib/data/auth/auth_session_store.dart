import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'business_auth_service.dart';

class AuthSessionPersistenceException implements Exception {
  const AuthSessionPersistenceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthSessionStore {
  AuthSessionStore() : _storage = const FlutterSecureStorage();

  static const _sessionKey = 'business_auth_session';

  final FlutterSecureStorage _storage;

  Future<void> save(BusinessAuthSession session) async {
    final value = jsonEncode({
      'token': session.token,
      'token_type': session.tokenType,
      'expires_in': session.expiresIn,
      'expires_at': session.expiresAt.toUtc().toIso8601String(),
      'business_id': session.businessId,
      'mobile': session.mobile,
    });
    await _runStorageOperation(
      () => _storage.write(key: _sessionKey, value: value),
    );
  }

  Future<BusinessAuthSession?> restore() async {
    final value = await _runStorageOperation(
      () => _storage.read(key: _sessionKey),
    );
    if (value == null) return null;

    final Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(value);
      if (decoded is! Map<String, dynamic>) {
        throw const AuthSessionPersistenceException(
          'Saved sign-in data is invalid. Sign in again.',
        );
      }
      data = decoded;
    } on FormatException {
      throw const AuthSessionPersistenceException(
        'Saved sign-in data is invalid. Sign in again.',
      );
    }

    final expiresAtValue = data['expires_at'];
    final expiresAt = expiresAtValue is String
        ? DateTime.tryParse(expiresAtValue)
        : null;
    if (expiresAt == null) {
      throw const AuthSessionPersistenceException(
        'Saved sign-in data is invalid. Sign in again.',
      );
    }
    if (!expiresAt.isAfter(DateTime.now().toUtc())) {
      await clear();
      return null;
    }

    return BusinessAuthSession(
      token: _requiredString(data, 'token'),
      tokenType: _requiredString(data, 'token_type'),
      expiresIn: _requiredInt(data, 'expires_in'),
      expiresAt: expiresAt,
      businessId: _requiredString(data, 'business_id'),
      mobile: _requiredString(data, 'mobile'),
    );
  }

  Future<void> clear() =>
      _runStorageOperation(() => _storage.delete(key: _sessionKey));

  String _requiredString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is String && value.isNotEmpty) return value;
    throw const AuthSessionPersistenceException(
      'Saved sign-in data is invalid. Sign in again.',
    );
  }

  int _requiredInt(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is int && value > 0) return value;
    throw const AuthSessionPersistenceException(
      'Saved sign-in data is invalid. Sign in again.',
    );
  }

  Future<T> _runStorageOperation<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on PlatformException {
      throw const AuthSessionPersistenceException(
        'Secure sign-in storage is unavailable. Check device storage and try again.',
      );
    } on MissingPluginException {
      throw const AuthSessionPersistenceException(
        'Secure sign-in storage is unavailable. Check device storage and try again.',
      );
    }
  }
}
