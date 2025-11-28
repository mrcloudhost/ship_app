import 'dart:convert'; // Untuk jsonEncode
import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';

class InspectionService {
  final ApiClient _apiClient;

  InspectionService(this._apiClient);

  Future<bool> submitInspection(Map<String, dynamic> data) async {
    try {
      // Backend mengharapkan checklist_data sebagai JSON Object,
      // tapi gorm backend menyimpannya sebagai []byte (JSON Blob).
      // Jadi kita kirim object map biasa, nanti Dio yang handle serialisasinya.

      final response = await _apiClient.dio.post('/api/inspection', data: data);
      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Submit Inspeksi: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Error Lain: $e");
      return false;
    }
  }
}
