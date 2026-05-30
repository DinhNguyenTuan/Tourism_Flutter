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