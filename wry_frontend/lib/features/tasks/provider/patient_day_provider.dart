import 'package:flutter/foundation.dart';
import 'package:wry_frontend/features/tasks/models/patient_task.dart';
import 'package:wry_frontend/features/tasks/service/task_service.dart';
import 'package:wry_frontend/services/api_exception.dart';

class PatientDayProvider extends ChangeNotifier {
  PatientDayProvider({TaskService? service}) : _service = service ?? TaskService();

  final TaskService _service;

  List<PatientTask> _tasks = const [];
  List<PatientTask> get tasks => _tasks;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _service.patientTasks();
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'No se pudieron cargar tus tareas.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> execute(
    PatientTask task,
    String status, {
    int? answeredOptionId,
  }) async {
    _errorMessage = null;
    try {
      await _service.execute(
        taskId: task.id,
        status: status,
        answeredOptionId: answeredOptionId,
      );
      _tasks = _tasks
          .map(
            (item) => item.id == task.id
                ? _withStatus(item, status)
                : item,
          )
          .toList(growable: false);
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo guardar la tarea.';
      notifyListeners();
      return false;
    }
  }

  PatientTask _withStatus(PatientTask task, String status) {
    return PatientTask(
      id: task.id,
      groupId: task.groupId,
      patientId: task.patientId,
      title: task.title,
      category: task.category,
      type: task.type,
      instructions: task.instructions,
      durationMinutes: task.durationMinutes,
      imageBase64: task.imageBase64,
      latestStatus: status,
      options: task.options,
    );
  }
}
