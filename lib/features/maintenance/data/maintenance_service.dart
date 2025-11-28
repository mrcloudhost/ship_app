import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../domain/maintenance_model.dart';

class MaintenanceService {
  final ApiClient _apiClient;

  MaintenanceService(this._apiClient);

  // 1. Ambil Daftar Perawatan (GET)
  Future<List<MaintenanceModel>> getMaintenanceLogs({
    String department = 'DECK',
  }) async {
    try {
      final response = await _apiClient.dio.get(
        '/api/maintenance',
        queryParameters: {'department': department},
      );

      if (response.statusCode == 200) {
        final List data = response.data['data'];
        return data.map((json) => MaintenanceModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("Error Get Logs: $e");
      return [];
    }
  }

  // 2. Kirim Laporan Baru (POST)
  Future<bool> createLog(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        '/api/maintenance',
        data: data,
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Error Create Log: $e");
      return false;
    }
  }
}
