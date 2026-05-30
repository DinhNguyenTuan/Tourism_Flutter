import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/constants/storage_keys.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
              ),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  Future<void> set(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> get(String key) async {
    return await _storage.read(key: key);
  }

  String? getSync(String key) {
    return _storage.read(key: key).toString();
  }

  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }

  Future<bool> containsKey(String key) async {
    return await _storage.containsKey(key: key);
  }

  // Convenience methods
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await set(StorageKeys.accessToken, accessToken);
    await set(StorageKeys.refreshToken, refreshToken);
    await set(StorageKeys.isLoggedIn, 'true');
  }

  Future<void> clearTokens() async {
    await delete(StorageKeys.accessToken);
    await delete(StorageKeys.refreshToken);
    await delete(StorageKeys.isLoggedIn);
    await delete(StorageKeys.userData);
  }

  Future<bool> hasValidTokens() async {
    final token = await get(StorageKeys.accessToken);
    return token != null && token.isNotEmpty;
  }
}