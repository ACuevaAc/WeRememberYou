import 'package:dio/dio.dart';
import 'package:wry_frontend/features/family_groups/models/create_patient_result.dart';
import 'package:wry_frontend/features/family_groups/models/family_group.dart';
import 'package:wry_frontend/services/api_client.dart';
import 'package:wry_frontend/services/api_exception.dart';

class FamilyGroupService {
  Future<List<FamilyGroup>> myGroups() async {
    try {
      final response = await ApiClient.dio.get('/groups/my-groups');
      final data = response.data;
      if (data is! List) return const [];

      return data
          .whereType<Map>()
          .map((item) => FamilyGroup.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<CreatePatientResult> createPatient({
    required String name,
    String? phone,
    String? medicalNotes,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/groups/create-patient',
        data: {
          'patient_name': name,
          'patient_phone': phone,
          'medical_notes': medicalNotes,
        },
      );
      return CreatePatientResult.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> joinGroup(String inviteCode) async {
    try {
      await ApiClient.dio.post(
        '/groups/join',
        data: {'invite_code': inviteCode},
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<Map<String, dynamic>> linkDevice(String inviteCode) async {
    try {
      final response = await ApiClient.dio.post(
        '/patient/link',
        data: {'invite_code': inviteCode},
      );
      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
