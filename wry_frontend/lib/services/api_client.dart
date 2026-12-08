import 'package:dio/dio.dart';
import 'package:wry_frontend/config/api_config.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = ApiClient.token;
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

abstract final class ApiClient {
  static String? token;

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
  )..interceptors.add(AuthInterceptor());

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
