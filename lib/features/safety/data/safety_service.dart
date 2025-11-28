import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';

class SafetyService {
  final ApiClient _apiClient;

  SafetyService(this._apiClient);

  // Kirim Hot Work Permit (CNM-042)
  Future<bool> createHotWork(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        '/api/safety/hot-work',
        data: data,
      );
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Lapor Hot Work: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Error Lain: $e");
      return false;
    }
  }

  Future<bool> createEnclosedSpace(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        '/api/safety/enclosed-space',
        data: data,
      );
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Lapor Enclosed Space: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Error Lain: $e");
      return false;
    }
  }
}
