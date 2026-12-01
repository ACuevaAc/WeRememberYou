class ApiConfig {
  /// URL de la API en la nube (Render). Es la que se usa por defecto.
  /// Para apuntar a un backend local al compilar:
  /// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://werememberyou.onrender.com/api',
  );

  static String get baseUrl => _baseUrl;
}
