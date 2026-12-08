import 'package:flutter_test/flutter_test.dart';
import 'package:wry_frontend/features/family_groups/models/family_group.dart';

void main() {
  test('el propietario recibe invite_code y se marca como owner', () {
    final group = FamilyGroup.fromJson({
      'group_id': 1,
      'group_name': 'Grupo de María',
      'invite_code': 'ABC123',
      'role_in_group': 'Propietario',
      'patient': {
        'id': 5,
        'name': 'María',
        'phone': '600111222',
        'medical_notes': 'Notas',
      },
    });

    expect(group.isOwner, isTrue);
    expect(group.inviteCode, 'ABC123');
    expect(group.patient.phone, '600111222');
  });

  test('el invitado no recibe invite_code y los datos son nulos', () {
    final group = FamilyGroup.fromJson({
      'group_id': 1,
      'group_name': 'Grupo de María',
      'role_in_group': 'Invitado',
      'patient': {
        'id': 5,
        'name': 'María',
        'phone': null,
        'medical_notes': null,
      },
    });

    expect(group.isOwner, isFalse);
    expect(group.inviteCode, isNull);
    expect(group.patient.phone, isNull);
  });
}
