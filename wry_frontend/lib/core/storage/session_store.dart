import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:wry_frontend/models/active_patient.dart';

class SessionStore {
  SessionStore._();

  static final SessionStore instance = SessionStore._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ActivePatient? _activePatient;
  ActivePatient? get activePatient => _activePatient;

  Future<void> loadActivePatient() async {
    try {
      final raw = await _storage.read(key: 'active_patient');
      if (raw == null) return;
      _activePatient = ActivePatient.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return;
    }
  }

  Future<void> saveActivePatient(ActivePatient patient) async {
    _activePatient = patient;
    await _storage.write(
      key: 'active_patient',
      value: jsonEncode(patient.toJson()),
    );
  }

  Future<void> clearActivePatient() async {
    _activePatient = null;
    await _storage.delete(key: 'active_patient');
  }
}
