import 'package:wry_frontend/features/tasks/models/task_option.dart';

class PatientTask {
  final int id;
  final int groupId;
  final int patientId;
  final String title;
  final String category;
  final String type;
  final String? instructions;
  final int? durationMinutes;
  final String? imageBase64;
  final String? latestStatus;
  final List<TaskOption> options;

  const PatientTask({
    required this.id,
    required this.groupId,
    required this.patientId,
    required this.title,
    required this.category,
    required this.type,
    this.instructions,
    this.durationMinutes,
    this.imageBase64,
    this.latestStatus,
    required this.options,
  });

  bool get isQuiz => type == 'quiz';
  bool get isDone => latestStatus == 'done';
  bool get isSkipped => latestStatus == 'skipped';

  factory PatientTask.fromJson(Map<String, dynamic> json) {
    final execution = json['latest_execution'];
    final rawOptions = json['options'];

    return PatientTask(
      id: (json['id'] as num).toInt(),
      groupId: (json['group_id'] as num).toInt(),
      patientId: (json['patient_id'] as num).toInt(),
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      type: (json['type'] ?? 'template').toString(),
      instructions: json['instructions']?.toString(),
      durationMinutes: (json['duration_minutes'] as num?)?.toInt(),
      imageBase64: json['image_base64']?.toString(),
      latestStatus: execution is Map ? execution['status']?.toString() : null,
      options: rawOptions is List
          ? rawOptions
              .whereType<Map>()
              .map((item) => TaskOption.fromJson(Map<String, dynamic>.from(item)))
              .toList(growable: false)
          : const [],
    );
  }
}
