import 'package:flutter/foundation.dart';
import 'package:wry_frontend/features/tasks/models/task_template.dart';
import 'package:wry_frontend/features/tasks/service/task_service.dart';
import 'package:wry_frontend/services/api_exception.dart';

class TaskTemplatesProvider extends ChangeNotifier {
  TaskTemplatesProvider({TaskService? service})
      : _service = service ?? TaskService();

  final TaskService _service;

  List<TaskTemplate> _templates = const [];
  List<TaskTemplate> get templates => _templates;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _templates = await _service.templates();
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'No se pudieron cargar las plantillas.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<TaskTemplate> byCategory(String category) {
    return _templates.where((item) => item.category == category).toList();
  }
}
