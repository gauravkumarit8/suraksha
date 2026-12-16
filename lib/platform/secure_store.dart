import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/ports.dart';

/// Android Keystore-backed storage for contacts, name and SOS history.
class SecureKeyValueStore implements KeyValueStore {
  SecureKeyValueStore() : _storage = const FlutterSecureStorage();
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      // Unreadable (e.g. keystore reset): behave as empty, never crash.
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (_) {}
  }
}
