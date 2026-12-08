import 'package:flutter_test/flutter_test.dart';
import 'package:wry_frontend/features/family_groups/models/family_group.dart';
import 'package:wry_frontend/features/family_groups/provider/family_groups_provider.dart';
import 'package:wry_frontend/features/family_groups/service/family_group_service.dart';

class _FakeFamilyGroupService extends FamilyGroupService {
  @override
  Future<List<FamilyGroup>> myGroups() async {
    return [
      const FamilyGroup(
        id: 1,
        name: 'Grupo de María',
        roleInGroup: 'Propietario',
        inviteCode: 'ABC123',
        patient: GroupPatient(
          id: 5,
          name: 'María',
          phone: '600111222',
          medicalNotes: 'Notas',
        ),
      ),
    ];
  }
}

void main() {
  test('load rellena la lista de grupos', () async {
    final provider = FamilyGroupsProvider(service: _FakeFamilyGroupService());

    await provider.load();

    expect(provider.isLoading, isFalse);
    expect(provider.errorMessage, isNull);
    expect(provider.groups, hasLength(1));
    expect(provider.groups.first.patient.name, 'María');
  });

  test('clear vacía la lista', () async {
    final provider = FamilyGroupsProvider(service: _FakeFamilyGroupService());

    await provider.load();
    provider.clear();

    expect(provider.groups, isEmpty);
  });
}
