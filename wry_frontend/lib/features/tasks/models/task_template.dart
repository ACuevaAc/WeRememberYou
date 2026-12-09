class TaskTemplate {
  final int id;
  final String title;
  final String category;
  final String instructions;
  final int? durationMinutes;

  const TaskTemplate({
    required this.id,
    required this.title,
    required this.category,
    required this.instructions,
    this.durationMinutes,
  });

  factory TaskTemplate.fromJson(Map<String, dynamic> json) {
    return TaskTemplate(
      id: (json['id'] as num).toInt(),
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      instructions: (json['instructions'] ?? '').toString(),
      durationMinutes: (json['duration_minutes'] as num?)?.toInt(),
    );
  }
}
