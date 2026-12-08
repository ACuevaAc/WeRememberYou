class ApiConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static const String _baseUrl = 'https://werememberyou.onrender.com/api';

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    return _baseUrl;
  }
}
