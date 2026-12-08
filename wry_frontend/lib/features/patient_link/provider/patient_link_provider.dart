import 'package:flutter/foundation.dart';
import 'package:wry_frontend/features/family_groups/service/family_group_service.dart';
import 'package:wry_frontend/services/api_exception.dart';

class PatientLinkProvider extends ChangeNotifier {
  final FamilyGroupService _service = FamilyGroupService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<Map<String, dynamic>?> link(String inviteCode) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _service.linkDevice(inviteCode);
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo vincular el dispositivo.';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
