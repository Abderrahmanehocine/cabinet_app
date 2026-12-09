import 'package:flutter/foundation.dart';

class Config {
  /// Surcharge possible : flutter run --dart-define=API_URL=http://192.168.1.20:8000
  static const _env = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_env.isNotEmpty) return _env;
    // L'émulateur Android voit le PC hôte via 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }
}
