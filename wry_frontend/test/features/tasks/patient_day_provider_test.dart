import 'package:flutter_test/flutter_test.dart';
import 'package:wry_frontend/features/tasks/models/patient_task.dart';
import 'package:wry_frontend/features/tasks/models/task_template.dart';
import 'package:wry_frontend/features/tasks/provider/patient_day_provider.dart';
import 'package:wry_frontend/features/tasks/provider/task_templates_provider.dart';
import 'package:wry_frontend/features/tasks/service/task_service.dart';

class _FakeTaskService extends TaskService {
  @override
  Future<List<PatientTask>> patientTasks() async {
    return [
      const PatientTask(
        id: 1,
        groupId: 2,
        patientId: 3,
        title: 'Tarea',
        category: 'cognitive',
        type: 'template',
        options: [],
      ),
    ];
  }

  @override
  Future<void> execute({
    required int taskId,
    required String status,
    int? answeredOptionId,
  }) async {}

  @override
  Future<List<TaskTemplate>> templates() async {
    return const [
      TaskTemplate(
        id: 1,
        title: 'Cognitiva',
        category: 'cognitive',
        instructions: 'Hazlo',
      ),
      TaskTemplate(
        id: 2,
        title: 'Física',
        category: 'mobility',
        instructions: 'Muévete',
      ),
    ];
  }
}

void main() {
  test('execute actualiza el estado de la tarea', () async {
    final provider = PatientDayProvider(service: _FakeTaskService());

    await provider.load();
    final ok = await provider.execute(provider.tasks.first, 'done');

    expect(ok, isTrue);
    expect(provider.tasks.first.isDone, isTrue);
  });

  test('byCategory filtra las plantillas', () async {
    final provider = TaskTemplatesProvider(service: _FakeTaskService());

    await provider.load();

    expect(provider.byCategory('mobility'), hasLength(1));
    expect(provider.byCategory('mobility').first.title, 'Física');
  });
}
