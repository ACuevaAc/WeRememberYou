import 'package:flutter_test/flutter_test.dart';
import 'package:wry_frontend/features/tasks/models/patient_task.dart';

void main() {
  test('parsea una tarea con opciones y último estado', () {
    final task = PatientTask.fromJson({
      'id': 1,
      'group_id': 2,
      'patient_id': 3,
      'title': '¿Quién es tu hija?',
      'category': 'orientation',
      'type': 'quiz',
      'latest_execution': {'status': 'done', 'executed_at': '2026-12-09'},
      'options': [
        {'id': 10, 'label': 'María', 'is_correct': true},
        {'id': 11, 'label': 'Laura', 'is_correct': false},
      ],
    });

    expect(task.isQuiz, isTrue);
    expect(task.isDone, isTrue);
    expect(task.options, hasLength(2));
    expect(task.options.first.label, 'María');
  });

  test('una tarea sin ejecución está pendiente', () {
    final task = PatientTask.fromJson({
      'id': 1,
      'group_id': 2,
      'patient_id': 3,
      'title': 'Nombrar animales',
      'category': 'cognitive',
      'type': 'template',
      'options': [],
    });

    expect(task.isDone, isFalse);
    expect(task.isSkipped, isFalse);
  });
}
