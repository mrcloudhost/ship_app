import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';

class CertificateService {
  final ApiClient _apiClient;

  CertificateService(this._apiClient);

  Future<List<Map<String, dynamic>>> getCertificates() async {
    try {
      final response = await _apiClient.dio.get('/api/certificate');
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      return [];
    } catch (e) {
      print("Gagal ambil sertifikat: $e");
      return [];
    }
  }

  Future<bool> createCertificate(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(
        '/api/certificate',
        data: data,
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Gagal simpan sertifikat: $e");
      return false;
    }
  }
}
