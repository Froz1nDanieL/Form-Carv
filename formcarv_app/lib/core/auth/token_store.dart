import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStore {
  TokenStore._();

  static final TokenStore instance = TokenStore._();

  static const _storage = FlutterSecureStorage();
  static const _tokenNameKey = 'auth.tokenName';
  static const _tokenPrefixKey = 'auth.tokenPrefix';
  static const _tokenValueKey = 'auth.tokenValue';
  static const _userKey = 'auth.user';

  Future<AuthToken?> read() async {
    final tokenValue = await _storage.read(key: _tokenValueKey);
    if (tokenValue == null || tokenValue.isEmpty) {
      return null;
    }
    return AuthToken(
      tokenName: await _storage.read(key: _tokenNameKey) ?? 'Authorization',
      tokenPrefix: await _storage.read(key: _tokenPrefixKey),
      tokenValue: tokenValue,
    );
  }

  Future<void> save(AuthToken token) async {
    await _storage.write(key: _tokenNameKey, value: token.tokenName);
    if (token.tokenPrefix == null || token.tokenPrefix!.isEmpty) {
      await _storage.delete(key: _tokenPrefixKey);
    } else {
      await _storage.write(key: _tokenPrefixKey, value: token.tokenPrefix);
    }
    await _storage.write(key: _tokenValueKey, value: token.tokenValue);
  }

  Future<Map<String, dynamic>?> readUser() async {
    final value = await _storage.read(key: _userKey);
    if (value == null || value.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(value) as Map<String, dynamic>;
    } on FormatException {
      await _storage.delete(key: _userKey);
      return null;
    }
  }

  Future<void> saveUser(Map<String, dynamic> user) {
    return _storage.write(key: _userKey, value: jsonEncode(user));
  }

  Future<void> saveSession(AuthToken token, Map<String, dynamic> user) async {
    await save(token);
    await saveUser(user);
  }

  Future<void> clear() async {
    await _storage.delete(key: _tokenNameKey);
    await _storage.delete(key: _tokenPrefixKey);
    await _storage.delete(key: _tokenValueKey);
    await _storage.delete(key: _userKey);
  }
}

class AuthToken {
  const AuthToken({
    required this.tokenName,
    required this.tokenValue,
    this.tokenPrefix,
  });

  final String tokenName;
  final String? tokenPrefix;
  final String tokenValue;

  String get headerValue {
    if (tokenPrefix == null || tokenPrefix!.isEmpty) {
      return tokenValue;
    }
    return '$tokenPrefix $tokenValue';
  }
}
