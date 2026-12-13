import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _tokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static final TokenStorage instance = TokenStorage();

  Future<String?> readToken() async {
    try {
      final value = await _storage.read(key: _tokenKey);
      if (value == null || value.trim().isEmpty) return null;
      return value;
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> saveToken(String token) async {
    try {
      await _storage.write(key: _tokenKey, value: token);
    } on MissingPluginException {
      // Abaikan jika dijalankan di lingkungan tes tanpa plugin platform.
    }
  }

  Future<void> clearToken() async {
    try {
      await _storage.delete(key: _tokenKey);
    } on MissingPluginException {
      // Abaikan jika dijalankan di lingkungan tes tanpa plugin platform.
    }
  }
}
