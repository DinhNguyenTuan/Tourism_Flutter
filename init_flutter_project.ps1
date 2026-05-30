# ============================================================
# Flutter Enterprise Architecture - Project Scaffold Generator
# ============================================================
# Author: Senior Flutter Developer
# Description: Tự động tạo cấu trúc thư mục Clean Architecture
#              kết hợp Feature-first cho dự án Flutter
#
# Cách sử dụng:
#   1. Mở PowerShell terminal
#   2. Chạy: .\init_flutter_project.ps1
#   3. Script sẽ tạo toàn bộ cấu trúc trong thư mục hiện tại
# ============================================================

param(
    [string]$ProjectName = "flutter_enterprise",
    [switch]$DryRun,
    [switch]$SkipConfirmation
)

$ErrorActionPreference = "Stop"
$ProjectRoot = $PWD.Path

# ============================================================
# Màu sắc cho console output
# ============================================================
function Write-Step { param([string]$msg) Write-Host "  [STEP] $msg" -ForegroundColor Cyan }
function Write-Success { param([string]$msg) Write-Host "  [OK] $msg" -ForegroundColor Green }
function Write-Warn { param([string]$msg) Write-Host "  [WARN] $msg" -ForegroundColor Yellow }
function Write-Error { param([string]$msg) Write-Host "  [ERROR] $msg" -ForegroundColor Red }
function Write-Header { param([string]$msg) Write-Host "`n=== $msg ===" -ForegroundColor Magenta }

# ============================================================
# Banner
# ============================================================
function Show-Banner {
    Write-Host @"

  _____ _____ _____ _____ _____ _____ _____
 |     |  _  |  |  |   __|_   _|   __|   __|
 |   --|     |  |  |   __| | | |   __|__   |
 |_____|__|__|_____|_____| |_| |_____|_____|
        Enterprise Architecture Scaffold v1.0

"@ -ForegroundColor Cyan
}

# ============================================================
# Tạo file base với nội dung boilerplate
# ============================================================
function New-File {
    param([string]$Path, [string]$Content)
    $dir = Split-Path -Parent $Path
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $fileDir = Split-Path -Parent $Path
    $fileName = Split-Path -Leaf $Path
    $fullPath = Join-Path $fileDir $fileName
    [System.IO.File]::WriteAllText((Resolve-Path $fullPath -ErrorAction SilentlyContinue).Path, $Content, [System.Text.UTF8Encoding]::new($true))
    Write-Success "$fullPath"
}

function Initialize-File {
    param([string]$Path, [string]$Content)
    $dir = Split-Path -Parent $Path
    if ($dir -and -not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    if (-not (Test-Path $Path)) {
        $parentDir = Split-Path -Parent $Path
        $fileName = Split-Path -Leaf $Path
        $fullPath = if ($parentDir) { Join-Path $parentDir $fileName } else { $fileName }
        [System.IO.File]::WriteAllText($fullPath, $Content, [System.Text.UTF8Encoding]::new($true))
        Write-Success "$fullPath"
    } else {
        Write-Warn "SKIPPED (exists): $Path"
    }
}

# ============================================================
# 1. CORE - Constants
# ============================================================
function New-AppConstants {
    $content = @'
class AppConstants {
  AppConstants._();

  static const String appName = 'Flutter Enterprise';
  static const String appVersion = '1.0.0';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Timeout
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Retry
  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);
}
'@
    Initialize-File "$ProjectRoot\lib\core\constants\app_constants.dart" $content
}

function New-StorageKeys {
    $content = @'
class StorageKeys {
  StorageKeys._();

  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userData = 'user_data';
  static const String isLoggedIn = 'is_logged_in';
  static const String lastLoginTime = 'last_login_time';
}
'@
    Initialize-File "$ProjectRoot\lib\core\constants\storage_keys.dart" $content
}

# ============================================================
# 2. CORE - Environment
# ============================================================
function New-Env {
    $content = @'
enum AppEnv { dev, staging, prod }

extension AppEnvExtension on AppEnv {
  String get name {
    switch (this) {
      case AppEnv.dev:
        return 'dev';
      case AppEnv.staging:
        return 'staging';
      case AppEnv.prod:
        return 'production';
    }
  }

  bool get isDev => this == AppEnv.dev;
  bool get isStaging => this == AppEnv.staging;
  bool get isProd => this == AppEnv.prod;
}
'@
    Initialize-File "$ProjectRoot\lib\core\env\env.dart" $content

    $configInterface = @'
import 'package:flutter/foundation.dart';

abstract class EnvConfig {
  String get baseUrl;
  String get apiVersion;
  String get envName;
  bool get enableLogs;
  bool get enableCertPinning;
}
'@
    Initialize-File "$ProjectRoot\lib\core\env\env_config.dart" $configInterface

    $dev = @'
import '../../../core/env/env_config.dart';

class DevEnvConfig implements EnvConfig {
  @override
  String get baseUrl => 'https://api.dev.example.com';

  @override
  String get apiVersion => 'v1';

  @override
  String get envName => 'development';

  @override
  bool get enableLogs => true;

  @override
  bool get enableCertPinning => false;
}
'@
    Initialize-File "$ProjectRoot\lib\core\env\dev_env.dart" $dev

    $staging = @'
import '../../../core/env/env_config.dart';

class StagingEnvConfig implements EnvConfig {
  @override
  String get baseUrl => 'https://api.staging.example.com';

  @override
  String get apiVersion => 'v1';

  @override
  String get envName => 'staging';

  @override
  bool get enableLogs => true;

  @override
  bool get enableCertPinning => false;
}
'@
    Initialize-File "$ProjectRoot\lib\core\env\staging_env.dart" $staging

    $prod = @'
import '../../../core/env/env_config.dart';

class ProdEnvConfig implements EnvConfig {
  @override
  String get baseUrl => 'https://api.example.com';

  @override
  String get apiVersion => 'v1';

  @override
  String get envName => 'production';

  @override
  bool get enableLogs => false;

  @override
  bool get enableCertPinning => true;
}
'@
    Initialize-File "$ProjectRoot\lib\core\env\prod_env.dart" $prod
}

# ============================================================
# 3. CORE - Error Handling
# ============================================================
function New-Exceptions {
    $content = @'
class ServerException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ServerException({required this.message, this.statusCode, this.data});

  @override
  String toString() => 'ServerException: $message (status: $statusCode)';
}

class NetworkException implements Exception {
  final String message;
  final dynamic originalError;

  NetworkException({required this.message, this.originalError});

  @override
  String toString() => 'NetworkException: $message';
}

class CacheException implements Exception {
  final String message;

  CacheException({required this.message});

  @override
  String toString() => 'CacheException: $message';
}

class UnauthorizedException implements Exception {
  final String message;

  UnauthorizedException({this.message = 'Unauthorized'});

  @override
  String toString() => 'UnauthorizedException: $message';
}

class RefreshTokenException implements Exception {
  final String message;

  RefreshTokenException({this.message = 'Failed to refresh token'});

  @override
  String toString() => 'RefreshTokenException: $message';
}

class ValidationException implements Exception {
  final String message;
  final Map<String, String>? fieldErrors;

  ValidationException({required this.message, this.fieldErrors});

  @override
  String toString() => 'ValidationException: $message';
}
'@
    Initialize-File "$ProjectRoot\lib\core\error\exceptions.dart" $content
}

function New-Failures {
    $content = @'
import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection'});
}

class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Cache error'});
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.message = 'Unauthorized'});
}

class ValidationFailure extends Failure {
  final Map<String, String>? fieldErrors;

  const ValidationFailure({
    required super.message,
    this.fieldErrors,
  });

  @override
  List<Object?> get props => [message, code, fieldErrors];
}

class UnknownFailure extends Failure {
  const UnknownFailure({super.message = 'An unknown error occurred'});
}
'@
    Initialize-File "$ProjectRoot\lib\core\error\failures.dart" $content
}

# ============================================================
# 4. CORE - Network (Dio Client + Interceptors)
# ============================================================
function New-ApiConstants {
    $content = @'
class ApiConstants {
  ApiConstants._();

  // Auth
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String register = '/auth/register';

  // User
  static const String userProfile = '/user/profile';
  static const String updateProfile = '/user/profile';
  static const String changePassword = '/user/change-password';

  // Common
  static const String home = '/home';
  static const String settings = '/settings';
}
'@
    Initialize-File "$ProjectRoot\lib\core\network\api_constants.dart" $content
}

function New-DioClient {
    $content = @'
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../core/env/env_config.dart';
import '../../core/network/dio_interceptors.dart';

class DioClient {
  late final Dio _dio;
  final EnvConfig _envConfig;

  DioClient({required EnvConfig envConfig})
      : _envConfig = envConfig,
        _dio = Dio() {
    _dio.options = BaseOptions(
      baseUrl: '${_envConfig.baseUrl}/${_envConfig.apiVersion}',
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    _dio.interceptors.addAll([
      AuthInterceptor(),
      RefreshTokenInterceptor(),
      if (_envConfig.enableLogs || kDebugMode) LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        logPrint: (obj) => debugPrint(obj.toString()),
      ),
    ]);
  }

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.patch<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }
}
'@
    Initialize-File "$ProjectRoot\lib\core\network\dio_client.dart" $content
}

function New-RetryInterceptor {
    $content = @'
import 'package:dio/dio.dart';

import '../../core/constants/app_constants.dart';

class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;

  RetryInterceptor({
    required this.dio,
    this.maxRetries = AppConstants.maxRetryAttempts,
  });

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    int retryCount = options.extra['retryCount'] ?? 0;

    if (_shouldRetry(err) && retryCount < maxRetries) {
      retryCount++;
      options.extra['retryCount'] = retryCount;

      await Future.delayed(AppConstants.retryDelay * retryCount);

      try {
        final response = await dio.fetch(options);
        handler.resolve(response);
        return;
      } catch (e) {
        handler.next(err);
        return;
      }
    }

    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError;
  }
}
'@
    Initialize-File "$ProjectRoot\lib\core\network\retry_interceptor.dart" $content
}

function New-DioInterceptors {
    $content = @'
import 'package:dio/dio.dart';

import '../../injection.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../core/constants/storage_keys.dart';
import 'retry_interceptor.dart';

/// Interceptor tự động đính kèm Access Token vào mọi request
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final storage = getIt<SecureStorageService>();

    // Skip attach token cho endpoint refresh token
    if (options.path.contains('refresh')) {
      return handler.next(options);
    }

    // Đọc access token từ SecureStorage và attach vào header
    String? token = storage.getSync(StorageKeys.accessToken);

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer \$token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
  }
}

/// Interceptor xử lý 401 Unauthorized: gọi refresh token và retry request
class RefreshTokenInterceptor extends Interceptor {
  static const String _kIsRetryKey = '_retry';
  static const String _kRetryCountKey = '_retryCount';

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    final options = err.requestOptions;

    // Tránh infinite loop: chỉ retry 1 lần
    if (options.extra[_kIsRetryKey] == true) {
      options.extra.remove(_kIsRetryKey);
      return handler.next(err);
    }

    // Lấy refresh token từ storage
    final storage = getIt<SecureStorageService>();
    final refreshToken = await storage.get(StorageKeys.refreshToken);

    if (refreshToken == null) {
      // Không có refresh token -> redirect login
      getIt<AppNavigator>().navigateToLogin(clearStack: true);
      return handler.next(err);
    }

    options.extra[_kIsRetryKey] = true;

    try {
      // Gọi API refresh token
      final dio = Dio();
      final response = await dio.post(
        '${options.baseUrl}/auth/refresh',
        data: {'refresh_token': refreshToken},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final newAccessToken = response.data['access_token'] as String?;
      final newRefreshToken = response.data['refresh_token'] as String?;

      if (newAccessToken != null) {
        // Lưu tokens mới
        await storage.set(StorageKeys.accessToken, newAccessToken);
        if (newRefreshToken != null) {
          await storage.set(StorageKeys.refreshToken, newRefreshToken);
        }

        // Retry request với token mới
        options.headers['Authorization'] = 'Bearer \$newAccessToken';

        final retryResponse = await Dio().fetch(options);
        return handler.resolve(retryResponse);
      }
    } catch (e) {
      // Refresh thất bại -> xóa token và redirect login
      await storage.delete(StorageKeys.accessToken);
      await storage.delete(StorageKeys.refreshToken);
      getIt<AppNavigator>().navigateToLogin(clearStack: true);
    }

    handler.next(err);
  }
}
'@
    Initialize-File "$ProjectRoot\lib\core\network\dio_interceptors.dart" $content
}

# ============================================================
# 5. CORE - Router
# ============================================================
function New-Routes {
    $content = @'
class Routes {
  Routes._();

  // Route paths
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';

  // Route names (for navigation)
  static const String splashName = 'splash';
  static const String loginName = 'login';
  static const String registerName = 'register';
  static const String homeName = 'home';
}
'@
    Initialize-File "$ProjectRoot\lib\core\router\routes.dart" $content
}

function New-AppRouter {
    $content = @'
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/home/presentation/pages/home_page.dart';

class AppRouter {
  final AuthBloc _authBloc;

  AppRouter({required AuthBloc authBloc}) : _authBloc = authBloc;

  late final GoRouter router = GoRouter(
    initialLocation: Routes.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final authState = _authBloc.state;
      final isLoggedIn = authState is AuthAuthenticated;
      final isLoggingIn = state.matchedLocation == Routes.login;

      // Nếu chưa đăng nhập và không phải trang login -> redirect login
      if (!isLoggedIn && !isLoggingIn && state.matchedLocation != Routes.splash) {
        return Routes.login;
      }

      // Nếu đã đăng nhập và đang ở trang login -> redirect home
      if (isLoggedIn && isLoggingIn) {
        return Routes.home;
      }

      return null;
    },
    refreshListenable: GoRouterRefreshStream(_authBloc.stream),
    routes: [
      GoRoute(
        path: Routes.splash,
        name: Routes.splashName,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: Routes.login,
        name: Routes.loginName,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: Routes.home,
        name: Routes.homeName,
        builder: (context, state) => const HomePage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: \${state.uri}'),
      ),
    ),
  );
}

/// Helper để GoRouter có thể lắng nghe BLoC state changes
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
'@
    Initialize-File "$ProjectRoot\lib\core\router\app_router.dart" $content
}

# ============================================================
# 6. CORE - Secure Storage Service
# ============================================================
function New-SecureStorageService {
    $content = @'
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
'@
    Initialize-File "$ProjectRoot\lib\core\storage\secure_storage_service.dart" $content
}

# ============================================================
# 7. CORE - Usecase Base
# ============================================================
function New-Usecase {
    $content = @'
import 'package:dartz/dartz.dart';

import '../error/failures.dart';

/// Base class cho tất cả UseCase
/// [Type] - kiểu return value
/// [Params] - kiểu input parameters
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Dùng cho các UseCase không cần tham số
class NoParams {
  const NoParams();
}
'@
    Initialize-File "$ProjectRoot\lib\core\usecases\usecase.dart" $content
}

# ============================================================
# 8. CORE - Utils
# ============================================================
function New-Extensions {
    $content = @'
extension StringExtensions on String {
  bool get isValidEmail {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  }

  bool get isValidPhone {
    return RegExp(r'^[0-9]{10,11}$').hasMatch(this);
  }

  String get capitalize {
    if (isEmpty) return this;
    return '\${this[0].toUpperCase()}\${substring(1)}';
  }
}

extension DateTimeExtensions on DateTime {
  String get toIso8601DateOnly {
    return '\$year-\$month-\$day';
  }

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }
}

extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => theme.textTheme;
  ColorScheme get colorScheme => theme.colorScheme;
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  double get screenWidth => mediaQuery.size.width;
  double get screenHeight => mediaQuery.size.height;

  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
'@
    Initialize-File "$ProjectRoot\lib\core\utils\extensions.dart" $content
}

function New-Helpers {
    $content = @'
import 'package:flutter/material.dart';

class Helpers {
  Helpers._();

  /// Chuyển đổi exception thành user-friendly message
  static String mapExceptionToMessage(dynamic exception) {
    if (exception is Exception) {
      final msg = exception.toString().toLowerCase();
      if (msg.contains('socket') || msg.contains('connection')) {
        return 'No internet connection. Please check your network.';
      }
      if (msg.contains('timeout')) {
        return 'Request timed out. Please try again.';
      }
      if (msg.contains('401') || msg.contains('unauthorized')) {
        return 'Session expired. Please log in again.';
      }
      if (msg.contains('403')) {
        return 'Access denied.';
      }
      if (msg.contains('404')) {
        return 'Resource not found.';
      }
      if (msg.contains('500')) {
        return 'Server error. Please try again later.';
      }
    }
    return 'Something went wrong. Please try again.';
  }

  /// Format số điện thoại Việt Nam
  static String formatPhoneNumber(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length == 10) {
      return '\${cleaned.substring(0, 3)}.\${cleaned.substring(3, 6)}.\${cleaned.substring(6)}';
    }
    return phone;
  }

  /// Debounce helper
  static VoidCallback debounce(VoidCallback fn, Duration delay) {
    Timer? timer;
    return () {
      timer?.cancel();
      timer = Timer(delay, fn);
    };
  }
}

class Timer {
  final Duration duration;
  final VoidCallback callback;
  bool _cancelled = false;

  Timer(this.duration, this.callback) {
    Future.delayed(duration, () {
      if (!_cancelled) callback();
    });
  }

  void cancel() {
    _cancelled = true;
  }
}
'@
    Initialize-File "$ProjectRoot\lib\core\utils\helpers.dart" $content
}

# ============================================================
# 9. SHARED - Theme
# ============================================================
function New-AppColors {
    $content = @'
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryLight = Color(0xFF60A5FA);
  static const Color primaryDark = Color(0xFF1D4ED8);

  // Secondary
  static const Color secondary = Color(0xFF10B981);
  static const Color secondaryLight = Color(0xFF34D399);
  static const Color secondaryDark = Color(0xFF059669);

  // Neutral
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFE2E8F0);

  // Text
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textHint = Color(0xFF94A3B8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Dark theme
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
}
'@
    Initialize-File "$ProjectRoot\lib\shared\theme\app_colors.dart" $content
}

function New-AppTextStyles {
    $content = @'
import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const String _fontFamily = 'Roboto';

  static TextStyle get displayLarge => const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 57,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.25,
      );

  static TextStyle get headlineLarge => const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get headlineMedium => const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get titleLarge => const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get titleMedium => const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
      );

  static TextStyle get bodyLarge => const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.5,
      );

  static TextStyle get bodyMedium => const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
      );

  static TextStyle get labelLarge => const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
      );

  static TextStyle get labelSmall => const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      );

  static TextStyle get error => const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.error,
      );
}
'@
    Initialize-File "$ProjectRoot\lib\shared\theme\app_text_styles.dart" $content
}

function New-AppDimensions {
    $content = @'
class AppDimensions {
  AppDimensions._();

  // Padding & Margin
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // Border Radius
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusFull = 9999.0;

  // Icon Size
  static const double iconSm = 16.0;
  static const double iconMd = 24.0;
  static const double iconLg = 32.0;
  static const double iconXl = 48.0;

  // Button Height
  static const double buttonHeightSm = 36.0;
  static const double buttonHeightMd = 48.0;
  static const double buttonHeightLg = 56.0;

  // Input Height
  static const double inputHeight = 56.0;

  // Elevation
  static const double elevationNone = 0.0;
  static const double elevationSm = 2.0;
  static const double elevationMd = 4.0;
  static const double elevationLg = 8.0;
}
'@
    Initialize-File "$ProjectRoot\lib\shared\theme\app_dimensions.dart" $content
}

function New-AppTheme {
    $content = @'
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.textOnPrimary,
        secondary: AppColors.secondary,
        onSecondary: AppColors.textOnPrimary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
        onError: AppColors.textOnPrimary,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
      ),
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.displayLarge,
        headlineLarge: AppTextStyles.headlineLarge,
        headlineMedium: AppTextStyles.headlineMedium,
        titleLarge: AppTextStyles.titleLarge,
        titleMedium: AppTextStyles.titleMedium,
        bodyLarge: AppTextStyles.bodyLarge,
        bodyMedium: AppTextStyles.bodyMedium,
        labelLarge: AppTextStyles.labelLarge,
        labelSmall: AppTextStyles.labelSmall,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.md,
          vertical: AppDimensions.md,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          minimumSize: const Size.fromHeight(AppDimensions.buttonHeightMd),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          ),
          textStyle: AppTextStyles.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppDimensions.buttonHeightMd),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          ),
          side: const BorderSide(color: AppColors.primary),
          textStyle: AppTextStyles.labelLarge,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryLight,
        onPrimary: AppColors.darkTextPrimary,
        secondary: AppColors.secondaryLight,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkTextPrimary,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.darkTextPrimary,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkBorder,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.md,
          vertical: AppDimensions.md,
        ),
      ),
    );
  }
}
'@
    Initialize-File "$ProjectRoot\lib\shared\theme\app_theme.dart" $content
}

# ============================================================
# 10. SHARED - Widgets
# ============================================================
function New-LoadingWidget {
    $content = @'
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LoadingWidget extends StatelessWidget {
  final double size;
  final Color? color;

  const LoadingWidget({
    super.key,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(
          color ?? AppColors.primary,
        ),
      ),
    );
  }
}

class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black26,
            child: const Center(
              child: LoadingWidget(size: 40),
            ),
          ),
      ],
    );
  }
}

class AppLoadingIndicator extends StatelessWidget {
  final String? message;

  const AppLoadingIndicator({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const LoadingWidget(size: 40),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}
'@
    Initialize-File "$ProjectRoot\lib\shared\widgets\loading_widget.dart" $content
}

# ============================================================
# 11. FEATURES - Auth
# ============================================================
function New-AuthDomain {
    # Entity
    $entity = @'
import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final String? avatar;
  final String? phone;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.avatar,
    this.phone,
  });

  @override
  List<Object?> get props => [id, email, name, avatar, phone];
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\domain\entities\user.dart" $entity

    # Repository Interface
    $repo = @'
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, String>> refreshToken();

  Future<Either<Failure, User?>> getCurrentUser();
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\domain\repositories\auth_repository.dart" $repo

    # UseCases
    $loginUsecase = @'
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  final String email;
  final String password;

  const LoginParams({required this.email, required this.password});
}

class LoginUseCase implements UseCase<User, LoginParams> {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  @override
  Future<Either<Failure, User>> call(LoginParams params) {
    return _repository.login(
      email: params.email,
      password: params.password,
    );
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\domain\usecases\login_usecase.dart" $loginUsecase

    $logoutUsecase = @'
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class LogoutUseCase implements UseCase<void, NoParams> {
  final AuthRepository _repository;

  LogoutUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) {
    return _repository.logout();
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\domain\usecases\logout_usecase.dart" $logoutUsecase

    $refreshUsecase = @'
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class RefreshTokenUseCase implements UseCase<String, NoParams> {
  final AuthRepository _repository;

  RefreshTokenUseCase(this._repository);

  @override
  Future<Either<Failure, String>> call(NoParams params) {
    return _repository.refreshToken();
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\domain\usecases\refresh_token_usecase.dart" $refreshUsecase

    # Barrel
    $barrel = @'
// Domain Layer Exports
export 'entities/user.dart';
export 'repositories/auth_repository.dart';
export 'usecases/login_usecase.dart';
export 'usecases/logout_usecase.dart';
export 'usecases/refresh_token_usecase.dart';
'@
    Initialize-File "$ProjectRoot\lib\features\auth\domain\auth.dart" $barrel
}

function New-AuthData {
    # Models
    $userModel = @'
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.name,
    super.avatar,
    super.phone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _\$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _\$UserModelToJson(this);

  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      email: user.email,
      name: user.name,
      avatar: user.avatar,
      phone: user.phone,
    );
  }

  User toEntity() => this;
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\data\models\user_model.dart" $userModel

    $authResponse = @'
import 'package:json_annotation/json_annotation.dart';

part 'auth_response_model.g.dart';

@JsonSerializable()
class AuthResponseModel {
  @JsonKey(name: 'access_token')
  final String accessToken;
  @JsonKey(name: 'refresh_token')
  final String refreshToken;
  final UserModel? user;

  const AuthResponseModel({
    required this.accessToken,
    required this.refreshToken,
    this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) =>
      _\$AuthResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _\$AuthResponseModelToJson(this);
}

@JsonSerializable()
class UserModel {
  final String id;
  final String email;
  final String name;
  final String? avatar;
  final String? phone;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.avatar,
    this.phone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _\$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _\$UserModelToJson(this);
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\data\models\auth_response_model.dart" $authResponse

    # DataSources
    $remoteDS = @'
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_response_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<AuthResponseModel> refreshToken(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient _dioClient;

  AuthRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        return AuthResponseModel.fromJson(response.data);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Login failed',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
        data: e.response?.data,
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dioClient.post(ApiConstants.logout);
    } on DioException catch (e) {
      // Logout không throw để tránh crash app
      // ignore: avoid_print
      print('Logout error: ${e.message}');
    }
  }

  @override
  Future<AuthResponseModel> refreshToken(String refreshToken) async {
    try {
      final response = await _dioClient.dio.post(
        ApiConstants.refreshToken,
        data: {'refresh_token': refreshToken},
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      return AuthResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      throw RefreshTokenException(
        message: e.response?.data['message'] ?? 'Refresh token failed',
      );
    }
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\data\datasources\auth_remote_datasource.dart" $remoteDS

    $localDS = @'
import 'dart:convert';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../models/auth_response_model.dart';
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
'@
    Initialize-File "$ProjectRoot\lib\features\auth\data\datasources\auth_local_datasource.dart" $localDS

    # Repository Implementation
    $repoImpl = @'
import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _remoteDataSource.login(
        email: email,
        password: password,
      );

      // Cache tokens
      await _localDataSource.cacheTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );

      // Cache user nếu có
      if (response.user != null) {
        await _localDataSource.cacheUser(response.user!);
        return Right(response.user!);
      }

      // Nếu API không trả user, lấy từ cache
      final cachedUser = await _localDataSource.getCachedUser();
      if (cachedUser != null) {
        return Right(cachedUser);
      }

      return const Left(ServerFailure(message: 'User data not found'));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _remoteDataSource.logout();
      await _localDataSource.clearCache();
      return const Right(null);
    } catch (e) {
      // Luôn clear local cache kể cả khi API fail
      await _localDataSource.clearCache();
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, String>> refreshToken() async {
    try {
      final refreshToken = await _localDataSource.getCachedRefreshToken();
      if (refreshToken == null) {
        return const Left(UnauthorizedFailure());
      }

      final response = await _remoteDataSource.refreshToken(refreshToken);

      await _localDataSource.cacheTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );

      return Right(response.accessToken);
    } on RefreshTokenException catch (e) {
      await _localDataSource.clearCache();
      return Left(UnauthorizedFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      final user = await _localDataSource.getCachedUser();
      return Right(user);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\data\repositories\auth_repository_impl.dart" $repoImpl
}

function New-AuthPresentation {
    # BLoC Events
    $events = @'
import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthRefreshTokenRequested extends AuthEvent {
  const AuthRefreshTokenRequested();
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\presentation\bloc\auth_event.dart" $events

    # BLoC States
    $states = @'
import 'package:equatable/equatable.dart';

import '../../domain/entities/user.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final User user;

  const AuthAuthenticated({required this.user});

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\presentation\bloc\auth_state.dart" $states

    # BLoC
    $bloc = @'
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/helpers.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;

  AuthBloc({
    required LoginUseCase loginUseCase,
    required LogoutUseCase logoutUseCase,
  })  : _loginUseCase = loginUseCase,
        _logoutUseCase = logoutUseCase,
        super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheck);
    on<AuthLoginRequested>(_onLogin);
    on<AuthLogoutRequested>(_onLogout);
  }

  Future<void> _onAuthCheck(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Check nếu user đã login từ trước (kiểm tra token trong storage)
    // Implement theo nhu cầu - tạm thời emit unauthenticated
    emit(const AuthUnauthenticated());
  }

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _loginUseCase(
      LoginParams(email: event.email, password: event.password),
    );

    result.fold(
      (failure) => emit(AuthError(message: Helpers.mapExceptionToMessage(failure))),
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _logoutUseCase(const NoParams());

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(const AuthUnauthenticated()),
    );
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\presentation\bloc\auth_bloc.dart" $bloc

    # Pages
    $splashPage = @'
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // Check auth status on splash
    context.read<AuthBloc>().add(const AuthCheckRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go(Routes.home);
        } else if (state is AuthUnauthenticated) {
          context.go(Routes.login);
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.flutter_dash,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Flutter Enterprise',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\presentation\pages\splash_page.dart" $splashPage

    $loginPage = @'
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(
            AuthLoginRequested(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go(Routes.home);
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 60),
                    Icon(
                      Icons.flutter_dash,
                      size: 80,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Welcome Back',
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sign in to continue',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@')) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _onLogin(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outlined),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: state is AuthLoading ? null : _onLogin,
                      child: state is AuthLoading
                          ? const LoadingWidget(color: Colors.white)
                          : const Text('Sign In'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\auth\presentation\pages\login_page.dart" $loginPage
}

# ============================================================
# 12. FEATURES - Home
# ============================================================
function New-HomeFeature {
    # Domain
    $entity = @'
import 'package:equatable/equatable.dart';

class HomeData extends Equatable {
  final String title;
  final String? subtitle;
  final List<HomeItem> items;

  const HomeData({
    required this.title,
    this.subtitle,
    this.items = const [],
  });

  @override
  List<Object?> get props => [title, subtitle, items];
}

class HomeItem extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;

  const HomeItem({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [id, name, description, imageUrl];
}
'@
    Initialize-File "$ProjectRoot\lib\features\home\domain\entities\home_data.dart" $entity

    $repo = @'
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/home_data.dart';

abstract class HomeRepository {
  Future<Either<Failure, HomeData>> getHomeData();
}
'@
    Initialize-File "$ProjectRoot\lib\features\home\domain\repositories\home_repository.dart" $repo

    $usecase = @'
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/home_data.dart';
import '../repositories/home_repository.dart';

class GetHomeDataUseCase implements UseCase<HomeData, NoParams> {
  final HomeRepository _repository;

  GetHomeDataUseCase(this._repository);

  @override
  Future<Either<Failure, HomeData>> call(NoParams params) {
    return _repository.getHomeData();
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\home\domain\usecases\get_home_data_usecase.dart" $usecase

    # Data
    $model = @'
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/home_data.dart';

part 'home_data_model.g.dart';

@JsonSerializable()
class HomeDataModel extends HomeData {
  const HomeDataModel({
    required super.title,
    super.subtitle,
    super.items,
  });

  factory HomeDataModel.fromJson(Map<String, dynamic> json) =>
      _\$HomeDataModelFromJson(json);

  Map<String, dynamic> toJson() => _\$HomeDataModelToJson(this);
}

@JsonSerializable()
class HomeItemModel extends HomeItem {
  const HomeItemModel({
    required super.id,
    required super.name,
    super.description,
    super.imageUrl,
  });

  factory HomeItemModel.fromJson(Map<String, dynamic> json) =>
      _\$HomeItemModelFromJson(json);

  Map<String, dynamic> toJson() => _\$HomeItemModelToJson(this);
}
'@
    Initialize-File "$ProjectRoot\lib\features\home\data\models\home_data_model.dart" $model

    $remoteDS = @'
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/home_data_model.dart';

abstract class HomeRemoteDataSource {
  Future<HomeDataModel> getHomeData();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final DioClient _dioClient;

  HomeRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<HomeDataModel> getHomeData() async {
    try {
      final response = await _dioClient.get(ApiConstants.home);

      if (response.statusCode == 200) {
        return HomeDataModel.fromJson(response.data);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to get home data',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data['message'] ?? e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\home\data\datasources\home_remote_datasource.dart" $remoteDS

    $repoImpl = @'
import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/home_data.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_datasource.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource _remoteDataSource;

  HomeRepositoryImpl({required HomeRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, HomeData>> getHomeData() async {
    try {
      final data = await _remoteDataSource.getHomeData();
      return Right(data);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\home\data\repositories\home_repository_impl.dart" $repoImpl

    # Presentation
    $events = @'
import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeDataRequested extends HomeEvent {
  const HomeDataRequested();
}

class HomeRefreshRequested extends HomeEvent {
  const HomeRefreshRequested();
}
'@
    Initialize-File "$ProjectRoot\lib\features\home\presentation\bloc\home_event.dart" $events

    $states = @'
import 'package:equatable/equatable.dart';

import '../../domain/entities/home_data.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final HomeData data;

  const HomeLoaded({required this.data});

  @override
  List<Object?> get props => [data];
}

class HomeError extends HomeState {
  final String message;

  const HomeError({required this.message});

  @override
  List<Object?> get props => [message];
}
'@
    Initialize-File "$ProjectRoot\lib\features\home\presentation\bloc\home_state.dart" $states

    $bloc = @'
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/helpers.dart';
import '../../domain/usecases/get_home_data_usecase.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetHomeDataUseCase _getHomeDataUseCase;

  HomeBloc({required GetHomeDataUseCase getHomeDataUseCase})
      : _getHomeDataUseCase = getHomeDataUseCase,
        super(const HomeInitial()) {
    on<HomeDataRequested>(_onDataRequested);
    on<HomeRefreshRequested>(_onRefreshRequested);
  }

  Future<void> _onDataRequested(
    HomeDataRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(const HomeLoading());
    await _fetchData(emit);
  }

  Future<void> _onRefreshRequested(
    HomeRefreshRequested event,
    Emitter<HomeState> emit,
  ) async {
    await _fetchData(emit);
  }

  Future<void> _fetchData(Emitter<HomeState> emit) async {
    final result = await _getHomeDataUseCase(const NoParams());

    result.fold(
      (failure) => emit(HomeError(message: Helpers.mapExceptionToMessage(failure))),
      (data) => emit(HomeLoaded(data: data)),
    );
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\home\presentation\bloc\home_bloc.dart" $bloc

    $page = @'
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(const HomeDataRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // TODO: trigger logout
            },
          ),
        ],
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is HomeError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<HomeBloc>().add(const HomeDataRequested());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is HomeLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<HomeBloc>().add(const HomeRefreshRequested());
              },
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    state.data.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  if (state.data.subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      state.data.subtitle!,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
'@
    Initialize-File "$ProjectRoot\lib\features\home\presentation\pages\home_page.dart" $page
}

# ============================================================
# 13. INJECTION (Dependency Injection)
# ============================================================
function New-Injection {
    $content = @'
import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'core/env/env.dart';
import 'core/env/env_config.dart';
import 'core/network/dio_client.dart';
import 'core/storage/secure_storage_service.dart';
import 'core/router/app_router.dart';

// Feature: Auth
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/datasources/auth_local_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/domain/usecases/logout_usecase.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

// Feature: Home
import 'features/home/data/datasources/home_remote_datasource.dart';
import 'features/home/data/repositories/home_repository_impl.dart';
import 'features/home/domain/usecases/get_home_data_usecase.dart';
import 'features/home/presentation/bloc/home_bloc.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // ============================================================
  // CORE - Environment
  // ============================================================
  final currentEnv = _detectEnvironment();
  getIt.registerSingleton<AppEnv>(currentEnv);

  EnvConfig envConfig;
  switch (currentEnv) {
    case AppEnv.dev:
      envConfig = DevEnvConfig();
      break;
    case AppEnv.staging:
      envConfig = StagingEnvConfig();
      break;
    case AppEnv.prod:
      envConfig = ProdEnvConfig();
      break;
  }
  getIt.registerSingleton<EnvConfig>(envConfig);

  // ============================================================
  // CORE - Storage
  // ============================================================
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
    ),
  );

  getIt.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(storage: getIt<FlutterSecureStorage>()),
  );

  // ============================================================
  // CORE - Network
  // ============================================================
  getIt.registerLazySingleton<DioClient>(
    () => DioClient(envConfig: getIt<EnvConfig>()),
  );

  // ============================================================
  // CORE - Router
  // ============================================================
  getIt.registerLazySingleton<AppRouter>(
    () => AppRouter(authBloc: getIt<AuthBloc>()),
  );

  // ============================================================
  // FEATURE: Auth
  // ============================================================

  // DataSources
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(dioClient: getIt<DioClient>()),
  );

  getIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(storage: getIt<SecureStorageService>()),
  );

  // Repository
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      localDataSource: getIt<AuthLocalDataSource>(),
    ),
  );

  // UseCases
  getIt.registerLazySingleton(() => LoginUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => LogoutUseCase(getIt<AuthRepository>()));

  // BLoC
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUseCase: getIt<LoginUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
    ),
  );

  // ============================================================
  // FEATURE: Home
  // ============================================================

  // DataSources
  getIt.registerLazySingleton<HomeRemoteDataSource>(
    () => HomeRemoteDataSourceImpl(dioClient: getIt<DioClient>()),
  );

  // Repository
  getIt.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(remoteDataSource: getIt<HomeRemoteDataSource>()),
  );

  // UseCase
  getIt.registerLazySingleton(
    () => GetHomeDataUseCase(getIt<HomeRepository>()),
  );

  // BLoC
  getIt.registerFactory<HomeBloc>(
    () => HomeBloc(getHomeDataUseCase: getIt<GetHomeDataUseCase>()),
  );
}

AppEnv _detectEnvironment() {
  // Có thể detect từ build flavor hoặc environment variable
  // Tạm thời hardcode là dev
  return AppEnv.dev;
}
'@
    Initialize-File "$ProjectRoot\lib\injection.dart" $content
}

# ============================================================
# 14. MAIN ENTRY POINT
# ============================================================
function New-Main {
    $content = @'
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/env/env.dart';
import 'core/router/app_router.dart';
import 'injection.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'shared/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize DI
  await configureDependencies();

  final env = getIt<AppEnv>();
  debugPrint('Running in ${env.name} environment');

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appRouter = getIt<AppRouter>();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => getIt<AuthBloc>(),
        ),
        // Add more BLoCs here as needed
      ],
      child: MaterialApp.router(
        title: 'Flutter Enterprise',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        routerConfig: _appRouter.router,
      ),
    );
  }
}
'@
    Initialize-File "$ProjectRoot\lib\main.dart" $content
}

# ============================================================
# 15. pubspec.yaml
# ============================================================
function New-Pubspec {
    $content = @'
name: flutter_enterprise
description: Flutter Enterprise Architecture Template with Clean Architecture & BLoC

publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_bloc: ^9.0.0
  equatable: ^2.0.7

  # Dependency Injection
  get_it: ^8.0.0
  injectable: ^2.5.0

  # Networking
  dio: ^5.8.0

  # Local Storage & Security
  flutter_secure_storage: ^9.2.4

  # Routing
  go_router: ^15.1.0

  # Functional Programming
  dartz: ^0.10.1

  # Data Classes & Serialization
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0

  # Utilities
  intl: ^0.20.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0

  # Code Generation
  build_runner: ^2.4.14
  injectable_generator: ^2.6.3
  freezed: ^2.5.7
  json_serializable: ^6.9.4

flutter:
  uses-material-design: true
'@
    Initialize-File "$ProjectRoot\pubspec.yaml" $content
}

# ============================================================
# 16. .gitignore
# ============================================================
function New-Gitignore {
    $content = @'
# Miscellaneous
*.class
*.log
*.pyc
*.swp
.DS_Store
.atom/
.buildlog/
.history
.svn/
migrate_working_dir/

# IntelliJ related
*.iml
*.ipr
*.iws
.idea/

# The .vscode folder contains launch configuration and tasks you configure in
# VS Code which you may wish to be included in version control, so this line
# is commented out by default.
#.vscode/

# Flutter/Dart/Pub related
**/doc/api/
**/ios/Flutter/.last_build_id
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
.packages
.pub-cache/
.pub/
/build/

# Environment files
.env
.env.*
!**/.env.template

# Symbolication related
app.*.symbols

# Obfuscation related
app.*.map.json

# Android Studio will place build artifacts here
/android/app/debug
/android/app/profile
/android/app/release
'@
    Initialize-File "$ProjectRoot\.gitignore" $content
}

# ============================================================
# 17. README
# ============================================================
function New-Readme {
    $content = @'
# Flutter Enterprise Architecture

A production-ready Flutter template implementing **Clean Architecture** with **Feature-first** organization and **BLoC** pattern.

## Architecture Overview

```
lib/
  core/           # Shared utilities, network, routing, DI
  shared/         # Theme, widgets, common components
  features/       # Feature modules (domain/data/presentation)
    [feature]/
      domain/     # Entities, Repository interfaces, UseCases
      data/       # Models, DataSources, Repository implementations
      presentation/# BLoC, Pages, Widgets
```

## Setup

```bash
flutter pub get
```

## Generate Code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Key Technologies

| Package | Purpose |
|---|---|
| flutter_bloc | State management |
| get_it + injectable | Dependency injection |
| dio + interceptors | HTTP client with auth refresh |
| flutter_secure_storage | Secure token storage |
| go_router | Declarative routing with guards |
| dartz | Functional error handling (Either) |
| freezed | Immutable data classes |
'@
    Initialize-File "$ProjectRoot\README.md" $content
}

# ============================================================
# HELPER: AppNavigator (dùng trong RefreshTokenInterceptor)
# ============================================================
function New-AppNavigator {
    $content = @'
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/router/routes.dart';

class AppNavigator {
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void navigateToLogin({bool clearStack = false}) {
    if (clearStack) {
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        Routes.login,
        (route) => false,
      );
    } else {
      navigatorKey.currentState?.pushNamed(Routes.login);
    }
  }

  void navigateToHome() {
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      Routes.home,
      (route) => false,
    );
  }

  void pop<T>([T? result]) {
    navigatorKey.currentState?.pop(result);
  }
}
'@
    Initialize-File "$ProjectRoot\lib\app_navigator.dart" $content
}

# ============================================================
# RUN ALL
# ============================================================
function Invoke-BuildScaffold {
    Show-Banner

    Write-Host "Project root: $ProjectRoot"
    $envValue = (Get-Item env:FLUTTER_ENV -ErrorAction SilentlyContinue).Value
    if ($null -eq $envValue) { $envValue = 'dev (default)' }
    Write-Host "Environment: $envValue"
    Write-Host ""

    if ($DryRun) {
        Write-Warn "DRY RUN - No files will be created"
        Write-Host ""
    }

    if (-not $SkipConfirmation -and -not $DryRun) {
        $confirm = Read-Host "Continue scaffolding? (y/n)"
        if ($confirm -ne 'y' -and $confirm -ne 'Y') {
            Write-Host "Aborted." -ForegroundColor Yellow
            return
        }
    }

    Write-Header "Creating Core Constants"
    New-AppConstants
    New-StorageKeys

    Write-Header "Creating Core Environment"
    New-Env

    Write-Header "Creating Core Error Handling"
    New-Exceptions
    New-Failures

    Write-Header "Creating Core Network (Dio + Interceptors)"
    New-ApiConstants
    New-DioClient
    New-RetryInterceptor
    New-DioInterceptors

    Write-Header "Creating Core Router (GoRouter)"
    New-Routes
    New-AppRouter

    Write-Header "Creating Core Storage"
    New-SecureStorageService

    Write-Header "Creating Core Usecase Base"
    New-Usecase

    Write-Header "Creating Core Utils"
    New-Extensions
    New-Helpers

    Write-Header "Creating Shared Theme"
    New-AppColors
    New-AppTextStyles
    New-AppDimensions
    New-AppTheme

    Write-Header "Creating Shared Widgets"
    New-LoadingWidget

    Write-Header "Creating Feature: Auth (Domain)"
    New-AuthDomain

    Write-Header "Creating Feature: Auth (Data)"
    New-AuthData

    Write-Header "Creating Feature: Auth (Presentation)"
    New-AuthPresentation

    Write-Header "Creating Feature: Home"
    New-HomeFeature

    Write-Header "Creating DI & Entry Point"
    New-Injection
    New-AppNavigator
    New-Main

    Write-Header "Creating Project Config"
    New-Pubspec
    New-Gitignore
    New-Readme

    Write-Header "Scaffolding Complete!"
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Green
    Write-Host "  1. cd $ProjectRoot" -ForegroundColor Cyan
    Write-Host "  2. flutter pub get" -ForegroundColor Cyan
    Write-Host "  3. flutter pub run build_runner build --delete-conflicting-outputs" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Then open lib/main.dart in your IDE and start building!" -ForegroundColor Green
}

# Execute
Invoke-BuildScaffold
