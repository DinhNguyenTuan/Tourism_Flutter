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