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