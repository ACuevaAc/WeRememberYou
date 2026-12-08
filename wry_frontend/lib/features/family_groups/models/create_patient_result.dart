class CreatePatientResult {
  final String inviteCode;
  final int groupId;
  final int patientId;
  final String patientName;

  const CreatePatientResult({
    required this.inviteCode,
    required this.groupId,
    required this.patientId,
    required this.patientName,
  });

  factory CreatePatientResult.fromJson(Map<String, dynamic> json) {
    final group = Map<String, dynamic>.from(json['group'] as Map);
    final patient = Map<String, dynamic>.from(json['patient'] as Map);

    return CreatePatientResult(
      inviteCode: json['invite_code'].toString(),
      groupId: (group['id'] as num).toInt(),
      patientId: (patient['id'] as num).toInt(),
      patientName: (patient['name'] ?? '').toString(),
    );
  }
}
