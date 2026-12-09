class TaskOption {
  final int id;
  final String label;
  final bool isCorrect;

  const TaskOption({
    required this.id,
    required this.label,
    required this.isCorrect,
  });

  factory TaskOption.fromJson(Map<String, dynamic> json) {
    return TaskOption(
      id: (json['id'] as num).toInt(),
      label: (json['label'] ?? '').toString(),
      isCorrect: json['is_correct'] == true,
    );
  }
}
