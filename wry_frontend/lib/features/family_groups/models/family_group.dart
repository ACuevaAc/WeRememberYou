class GroupPatient {
  final int id;
  final String name;
  final String? phone;
  final String? medicalNotes;

  const GroupPatient({
    required this.id,
    required this.name,
    this.phone,
    this.medicalNotes,
  });

  factory GroupPatient.fromJson(Map<String, dynamic> json) {
    return GroupPatient(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      phone: json['phone']?.toString(),
      medicalNotes: json['medical_notes']?.toString(),
    );
  }
}

class FamilyGroup {
  final int id;
  final String name;
  final String roleInGroup;
  final String? inviteCode;
  final GroupPatient patient;

  const FamilyGroup({
    required this.id,
    required this.name,
    required this.roleInGroup,
    required this.inviteCode,
    required this.patient,
  });

  bool get isOwner => inviteCode != null;

  factory FamilyGroup.fromJson(Map<String, dynamic> json) {
    return FamilyGroup(
      id: (json['group_id'] as num?)?.toInt() ?? 0,
      name: (json['group_name'] ?? '').toString(),
      roleInGroup: (json['role_in_group'] ?? '').toString(),
      inviteCode: json['invite_code']?.toString(),
      patient: GroupPatient.fromJson(
        Map<String, dynamic>.from(json['patient'] as Map? ?? const {}),
      ),
    );
  }
}
