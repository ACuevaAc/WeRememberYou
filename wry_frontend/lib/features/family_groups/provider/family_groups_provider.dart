import 'package:flutter/foundation.dart';
import 'package:wry_frontend/features/family_groups/models/create_patient_result.dart';
import 'package:wry_frontend/features/family_groups/models/family_group.dart';
import 'package:wry_frontend/features/family_groups/service/family_group_service.dart';
import 'package:wry_frontend/services/api_exception.dart';

class FamilyGroupsProvider extends ChangeNotifier {
  FamilyGroupsProvider({FamilyGroupService? service})
      : _service = service ?? FamilyGroupService();

  final FamilyGroupService _service;

  List<FamilyGroup> _groups = const [];
  List<FamilyGroup> get groups => _groups;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _groups = await _service.myGroups();
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'No se pudieron cargar los grupos.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<CreatePatientResult?> createPatient({
    required String name,
    String? phone,
    String? medicalNotes,
  }) async {
    _errorMessage = null;
    try {
      final result = await _service.createPatient(
        name: name,
        phone: phone,
        medicalNotes: medicalNotes,
      );
      await load();
      return result;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo crear el paciente.';
      notifyListeners();
      return null;
    }
  }

  Future<bool> joinGroup(String inviteCode) async {
    _errorMessage = null;
    try {
      await _service.joinGroup(inviteCode);
      await load();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo unir al grupo.';
      notifyListeners();
      return false;
    }
  }

  void clear() {
    _groups = const [];
    _errorMessage = null;
    notifyListeners();
  }
}
