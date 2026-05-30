import '../../../core/env/env_config.dart';

class DevEnvConfig implements EnvConfig {
  @override
  String get baseUrl => 'http://192.168.1.18:3000';

  @override
  String get apiVersion => '';

  @override
  String get envName => 'development';

  @override
  bool get enableLogs => true;

  @override
  bool get enableCertPinning => false;
}