import 'package:dio/dio.dart';
import 'package:wry_frontend/features/tasks/models/patient_task.dart';
import 'package:wry_frontend/features/tasks/models/task_template.dart';
import 'package:wry_frontend/services/api_client.dart';
import 'package:wry_frontend/services/api_exception.dart';

class TaskService {
  Future<List<TaskTemplate>> templates() async {
    try {
      final response = await ApiClient.dio.get('/task-templates');
      final data = response.data;
      if (data is! List) return const [];

      return data
          .whereType<Map>()
          .map((item) => TaskTemplate.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<PatientTask>> tasksForPatient(int groupId, int patientId) async {
    try {
      final response = await ApiClient.dio.get(
        '/groups/$groupId/patients/$patientId/tasks',
      );
      return _parseList(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> createFromTemplate({
    required int groupId,
    required int patientId,
    required TaskTemplate template,
  }) async {
    try {
      await ApiClient.dio.post(
        '/groups/$groupId/patients/$patientId/tasks',
        data: {
          'type': 'template',
          'title': template.title,
          'category': template.category,
          'instructions': template.instructions,
          'duration_minutes': template.durationMinutes,
        },
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> createQuiz({
    required int groupId,
    required int patientId,
    required String title,
    required String category,
    required List<String> options,
    required int correctIndex,
    String? instructions,
    String? imageBase64,
  }) async {
    try {
      await ApiClient.dio.post(
        '/groups/$groupId/patients/$patientId/tasks',
        data: {
          'type': 'quiz',
          'title': title,
          'category': category,
          'instructions': instructions,
          'image_base64': imageBase64,
          'options': [
            for (var i = 0; i < options.length; i++)
              {'label': options[i], 'is_correct': i == correctIndex},
          ],
        },
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> deleteTask(int taskId) async {
    try {
      await ApiClient.dio.delete('/tasks/$taskId');
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<PatientTask>> patientTasks() async {
    try {
      final response = await ApiClient.dio.get('/patient/tasks');
      return _parseList(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> execute({
    required int taskId,
    required String status,
    int? answeredOptionId,
  }) async {
    try {
      await ApiClient.dio.post(
        '/tasks/$taskId/executions',
        data: {
          'status': status,
          'answered_option_id': ?answeredOptionId,
        },
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  List<PatientTask> _parseList(dynamic data) {
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((item) => PatientTask.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }
}
