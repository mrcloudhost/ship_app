import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../domain/damage_model.dart';

class DamageService {
  final ApiClient _apiClient;

  DamageService(this._apiClient);

  // 1. Ambil Daftar Kerusakan
  Future<List<DamageModel>> getDamageReports({
    String department = 'DECK',
  }) async {
    try {
      final response = await _apiClient.dio.get(
        '/api/damage',
        queryParameters: {'department': department},
      );

      if (response.statusCode == 200) {
        final List data = response.data['data'];
        return data.map((json) => DamageModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("Error Get Damage: $e");
      return [];
    }
  }

  // 2. Lapor Kerusakan Baru (CNM-040)
  Future<bool> createDamageReport(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post('/api/damage', data: data);
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Lapor Kerusakan: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Error Lain: $e");
      return false;
    }
  }

  Future<bool> createRepairReport(Map<String, dynamic> data) async {
    try {
      // Endpoint ini akan menyimpan repair log & update status damage jadi REPAIRED
      final response = await _apiClient.dio.post('/api/repair', data: data);
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Lapor Perbaikan: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Error Lain: $e");
      return false;
    }
  }
}
