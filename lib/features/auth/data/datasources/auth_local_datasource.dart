import 'dart:convert';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheTokens({
    required String accessToken,
    required String refreshToken,
  });

  Future<String?> getCachedAccessToken();
  Future<String?> getCachedRefreshToken();

  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();

  Future<void> clearCache();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SecureStorageService _storage;

  AuthLocalDataSourceImpl({required SecureStorageService storage})
      : _storage = storage;

  @override
  Future<void> cacheTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  @override
  Future<String?> getCachedAccessToken() async {
    return await _storage.get(StorageKeys.accessToken);
  }

  @override
  Future<String?> getCachedRefreshToken() async {
    return await _storage.get(StorageKeys.refreshToken);
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    await _storage.set(StorageKeys.userData, jsonEncode(user.toJson()));
  }

  @override
  Future<UserModel?> getCachedUser() async {
    final jsonStr = await _storage.get(StorageKeys.userData);
    if (jsonStr == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(jsonStr));
    } catch (e) {
      throw CacheException(message: 'Failed to parse cached user');
    }
  }

  @override
  Future<void> clearCache() async {
    await _storage.clearTokens();
  }
}
