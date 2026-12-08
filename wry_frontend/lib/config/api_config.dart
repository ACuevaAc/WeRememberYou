import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static const String _releaseBaseUrl =
      'https://werememberyou.onrender.com/api';

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (kReleaseMode) return _releaseBaseUrl;
    if (kIsWeb) return 'http://localhost:8000/api';

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }

    return 'http://localhost:8000/api';
  }
}
