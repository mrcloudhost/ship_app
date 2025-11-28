import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';

class OperationalService {
  final ApiClient _apiClient;

  OperationalService(this._apiClient);

  // 1. Kirim Voyage Plan (CNM-024)
  Future<bool> createVoyagePlan(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post('/api/voyage', data: data);
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Lapor Voyage: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Error Lain: $e");
      return false;
    }
  }

  // 2. Kirim Laporan Bunker (CNM-043)
  Future<bool> createBunkerReport(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post('/api/bunker', data: data);
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Lapor Bunker: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Error Lain: $e");
      return false;
    }
  }
}
