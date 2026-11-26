import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _pcIp = '192.168.18.121';

  /// URL de la API en la nube. Se pasa al compilar:
  /// flutter run --dart-define=API_BASE_URL=https://tu-api.onrender.com/api
  static const String _cloudBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_cloudBaseUrl.isNotEmpty) {
      return _cloudBaseUrl;
    }

    if (kIsWeb) {
      return 'http://localhost:8000/api';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8000/api';
      case TargetPlatform.iOS:
        return 'http://localhost:8000/api';
      default:
        return 'http://$_pcIp:8000/api';
    }
  }
}
