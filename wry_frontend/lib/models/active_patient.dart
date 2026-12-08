class ActivePatient {
  final int groupId;
  final String groupName;
  final int patientId;
  final String patientName;
  final bool isOwner;

  const ActivePatient({
    required this.groupId,
    required this.groupName,
    required this.patientId,
    required this.patientName,
    required this.isOwner,
  });

  factory ActivePatient.fromJson(Map<String, dynamic> json) {
    return ActivePatient(
      groupId: json['group_id'] as int,
      groupName: json['group_name'] as String,
      patientId: json['patient_id'] as int,
      patientName: json['patient_name'] as String,
      isOwner: json['is_owner'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'group_id': groupId,
      'group_name': groupName,
      'patient_id': patientId,
      'patient_name': patientName,
      'is_owner': isOwner,
    };
  }
}
