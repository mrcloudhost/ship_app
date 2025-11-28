import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';

class DrillService {
  final ApiClient _apiClient;

  DrillService(this._apiClient);

  Future<bool> submitDrillReport(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post('/api/drill', data: data);
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Lapor Drill: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Error Lain: $e");
      return false;
    }
  }
}
