import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';

class ComplianceService {
  final ApiClient _apiClient;

  ComplianceService(this._apiClient);

  // 1. Lapor Insiden (CNM-002)
  Future<bool> reportIncident(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post('/api/incident', data: data);
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Lapor Insiden: ${e.response?.data}");
      return false;
    }
  }

  // 2. Catat Sampah (CNM-052)
  Future<bool> logGarbage(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post('/api/garbage', data: data);
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Lapor Sampah: ${e.response?.data}");
      return false;
    }
  }

  // 3. Checklist Operasional Harian (CNM-056)
  Future<bool> submitOpsChecklist(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post('/api/ops-check', data: data);
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Submit Checklist: ${e.response?.data}");
      return false;
    }
  }
}
