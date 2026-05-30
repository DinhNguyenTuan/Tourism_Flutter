import 'package:dio/dio.dart';

import '../../injection.dart';
import '../../app_navigator.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../core/constants/storage_keys.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final storage = getIt<SecureStorageService>();

    if (options.path.contains('refresh')) {
      return handler.next(options);
    }

    final String? token = storage.getSync(StorageKeys.accessToken);

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
  }
}

class RefreshTokenInterceptor extends Interceptor {
  static const String _kIsRetryKey = '_retry';

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    final options = err.requestOptions;

    if (options.extra[_kIsRetryKey] == true) {
      options.extra.remove(_kIsRetryKey);
      return handler.next(err);
    }

    final storage = getIt<SecureStorageService>();
    final refreshToken = await storage.get(StorageKeys.refreshToken);

    if (refreshToken == null) {
      getIt<AppNavigator>().navigateToLogin(clearStack: true);
      return handler.next(err);
    }

    options.extra[_kIsRetryKey] = true;

    try {
      final dio = Dio();
      final response = await dio.post(
        '${options.baseUrl}/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final newAccessToken = response.data['accessToken'] as String?;
      final newRefreshToken = response.data['refreshToken'] as String?;

      if (newAccessToken != null) {
        await storage.set(StorageKeys.accessToken, newAccessToken);
        if (newRefreshToken != null) {
          await storage.set(StorageKeys.refreshToken, newRefreshToken);
        }

        options.headers['Authorization'] = 'Bearer $newAccessToken';

        final retryResponse = await Dio().fetch(options);
        return handler.resolve(retryResponse);
      }
    } catch (e) {
      await storage.delete(StorageKeys.accessToken);
      await storage.delete(StorageKeys.refreshToken);
      getIt<AppNavigator>().navigateToLogin(clearStack: true);
    }

    handler.next(err);
  }
}
