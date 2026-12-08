import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;

    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        final message = first is List && first.isNotEmpty
            ? first.first.toString()
            : first.toString();
        return ApiException(message, statusCode: status);
      }

      final message = data['message'];
      if (message != null && message.toString().trim().isNotEmpty) {
        return ApiException(message.toString(), statusCode: status);
      }
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          'El servidor no respondió. Inténtalo de nuevo.',
        );
      case DioExceptionType.connectionError:
        return const ApiException('No se pudo conectar con el servidor.');
      case DioExceptionType.cancel:
        return const ApiException('La solicitud fue cancelada.');
      default:
        return ApiException(
          'No se pudo completar la solicitud (${status ?? 'sin respuesta'}).',
          statusCode: status,
        );
    }
  }

  @override
  String toString() => message;
}
