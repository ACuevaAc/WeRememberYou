import 'package:dio/dio.dart';
import 'package:wry_frontend/models/user_model.dart';
import 'package:wry_frontend/services/api_client.dart';
import 'package:wry_frontend/services/api_exception.dart';

class UserService {
  Future<List<UserModel>> fetchUsers(String token) async {
    try {
      final response = await ApiClient.dio.get(
        '/admin/users',
        options: ApiClient.authOptions(token),
      );

      final data = response.data;
      if (data is! List) return const [];

      return data
          .whereType<Map>()
          .map((item) => UserModel.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> toggleActive(int id, String token) async {
    try {
      await ApiClient.dio.patch(
        '/admin/users/$id/toggle-active',
        options: ApiClient.authOptions(token),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> deleteUser(int id, String token) async {
    try {
      await ApiClient.dio.delete(
        '/admin/users/$id',
        options: ApiClient.authOptions(token),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<UserModel> updateUser({
    required int id,
    required String token,
    required String name,
    required String email,
    required String role,
    String? phone,
  }) async {
    try {
      final response = await ApiClient.dio.put(
        '/admin/users/$id',
        options: ApiClient.authOptions(token),
        data: {'name': name, 'email': email, 'phone': phone, 'role': role},
      );

      final data = response.data;
      if (data is Map && data['user'] is Map) {
        return UserModel.fromJson(
          Map<String, dynamic>.from(data['user'] as Map),
        );
      }
      throw const ApiException('El servidor devolvió una respuesta no válida.');
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
