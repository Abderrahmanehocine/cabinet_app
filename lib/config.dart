import 'package:flutter/foundation.dart';

class Config {
  /// Override with: --dart-define=API_URL=http://10.0.2.2:8000
  static const _env = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_env.isNotEmpty) return _env;

    return 'https://hocine.alwaysdata.net';
  }
}