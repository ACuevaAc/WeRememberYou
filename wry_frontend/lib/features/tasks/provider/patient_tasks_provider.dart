import 'package:flutter/foundation.dart';
import 'package:wry_frontend/features/tasks/models/patient_task.dart';
import 'package:wry_frontend/features/tasks/models/task_template.dart';
import 'package:wry_frontend/features/tasks/service/task_service.dart';
import 'package:wry_frontend/services/api_exception.dart';

class PatientTasksProvider extends ChangeNotifier {
  PatientTasksProvider({TaskService? service})
      : _service = service ?? TaskService();

  final TaskService _service;

  int? _groupId;
  int? _patientId;

  List<PatientTask> _tasks = const [];
  List<PatientTask> get tasks => _tasks;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> load(int groupId, int patientId) async {
    _groupId = groupId;
    _patientId = patientId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _service.tasksForPatient(groupId, patientId);
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'No se pudieron cargar las tareas.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createFromTemplate(TaskTemplate template) async {
    final groupId = _groupId;
    final patientId = _patientId;
    if (groupId == null || patientId == null) return false;

    _errorMessage = null;
    try {
      await _service.createFromTemplate(
        groupId: groupId,
        patientId: patientId,
        template: template,
      );
      await load(groupId, patientId);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo crear la tarea.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> createQuiz({
    required String title,
    required String category,
    required List<String> options,
    required int correctIndex,
    String? instructions,
    String? imageBase64,
  }) async {
    final groupId = _groupId;
    final patientId = _patientId;
    if (groupId == null || patientId == null) return false;

    _errorMessage = null;
    try {
      await _service.createQuiz(
        groupId: groupId,
        patientId: patientId,
        title: title,
        category: category,
        options: options,
        correctIndex: correctIndex,
        instructions: instructions,
        imageBase64: imageBase64,
      );
      await load(groupId, patientId);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo crear la tarea.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTask(int taskId) async {
    _errorMessage = null;
    try {
      await _service.deleteTask(taskId);
      _tasks = _tasks.where((task) => task.id != taskId).toList(growable: false);
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo eliminar la tarea.';
      notifyListeners();
      return false;
    }
  }
}
