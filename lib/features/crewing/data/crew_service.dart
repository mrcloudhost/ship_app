import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';

class CrewService {
  final ApiClient _apiClient;

  CrewService(this._apiClient);

  // 1. Ambil Daftar Kru (Bisa filter status: ACTIVE / ON_LEAVE)
  Future<List<Map<String, dynamic>>> getCrewList({
    String status = 'ACTIVE',
  }) async {
    try {
      final response = await _apiClient.dio.get(
        '/api/crew',
        queryParameters: {'status': status},
      );

      if (response.statusCode == 200) {
        // Backend mengembalikan { "data": [...] }
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      return [];
    } catch (e) {
      print("Gagal Ambil Data Kru: $e");
      return [];
    }
  }

  // 2. Tambah Kru Baru
  Future<bool> addCrew(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post('/api/crew', data: data);
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Tambah Kru: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Error Lain: $e");
      return false;
    }
  }

  // 3. Mutasi Kru (Sign On) - CNM-097
  Future<bool> signOnCrew(int crewId, String vesselName, String rank) async {
    try {
      final response = await _apiClient.dio.post(
        '/api/crew/sign-on',
        data: {"crew_id": crewId, "vessel_name": vesselName, "rank": rank},
      );
      return response.statusCode == 200;
    } on DioException catch (e) {
      print("Gagal Sign-On: ${e.response?.data}");
      return false;
    }
  }

  // 4. Penilaian Kinerja (Appraisal) - CNM-036
  Future<bool> submitAppraisal(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        '/api/crew/appraisal',
        data: data,
      );
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Appraisal: ${e.response?.data}");
      return false;
    }
  }
}
