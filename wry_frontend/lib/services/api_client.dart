import 'package:dio/dio.dart';
import 'package:wry_frontend/config/api_config.dart';

abstract final class ApiClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  static Options authOptions(String token) {
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  static Future<void> warmUp() async {
    try {
      final uri = Uri.parse(ApiConfig.baseUrl);
      final root = '${uri.scheme}://${uri.authority}/';

      await dio.get<void>(root, options: Options(validateStatus: (_) => true));
    } catch (_) {
      return;
    }
  }
}
