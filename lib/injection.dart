import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'core/env/env.dart';
import 'core/env/env_config.dart';
import 'core/env/dev_env.dart';
import 'core/env/staging_env.dart';
import 'core/env/prod_env.dart';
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
import 'features/home/domain/repositories/home_repository.dart';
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
  getIt.registerLazySingleton<AuthBloc>(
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
    () => HomeBloc(),
  );
}

AppEnv _detectEnvironment() {
  // CÃ³ thá»ƒ detect tá»« build flavor hoáº·c environment variable
  // Táº¡m thá»i hardcode lÃ  dev
  return AppEnv.dev;
}