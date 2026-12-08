import 'package:flutter/foundation.dart';
import 'package:wry_frontend/core/storage/session_store.dart';
import 'package:wry_frontend/features/family_groups/models/family_group.dart';
import 'package:wry_frontend/models/active_patient.dart';

class ActivePatientProvider extends ChangeNotifier {
  ActivePatientProvider() {
    restore();
  }

  ActivePatient? _activePatient;
  ActivePatient? get activePatient => _activePatient;

  Future<void> restore() async {
    await SessionStore.instance.loadActivePatient();
    _activePatient = SessionStore.instance.activePatient;
    notifyListeners();
  }

  Future<void> selectFromGroup(FamilyGroup group) async {
    final patient = ActivePatient(
      groupId: group.id,
      groupName: group.name,
      patientId: group.patient.id,
      patientName: group.patient.name,
      isOwner: group.isOwner,
    );
    _activePatient = patient;
    notifyListeners();
    await SessionStore.instance.saveActivePatient(patient);
  }

  Future<void> clear() async {
    _activePatient = null;
    notifyListeners();
    await SessionStore.instance.clearActivePatient();
  }
}
