import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';

class ApprovalService {
  final ApiClient _apiClient;

  ApprovalService(this._apiClient);

  // Ambil Supply Request yang butuh approval
  // (Idealnya backend punya endpoint khusus filter status, tapi kita pakai list biasa dulu)
  Future<List<Map<String, dynamic>>> getPendingSupply() async {
    try {
      final response = await _apiClient.dio.get(
        '/api/supply',
      ); // Asumsi endpoint ini return semua
      if (response.statusCode == 200) {
        // endpoint ini return struct { data: [...] } tapi kita perlu casting
        // Di aplikasi real, gunakan endpoint backend khusus: /api/supply?status=DRAFT
        // Di sini kita filter manual di client side sementara
        /*
           Catatan: Idealnya Anda update backend '/api/supply' agar bisa filter status.
           Tapi untuk tutorial ini kita ambil semua lalu filter di UI.
        */
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Fungsi Approve Supply
  Future<bool> approveSupply(int id) async {
    try {
      await _apiClient.dio.put('/api/supply/$id/approve-master');
      return true;
    } catch (e) {
      return false;
    }
  }

  // Fungsi Approve Maintenance
  Future<bool> approveMaintenance(int id) async {
    try {
      await _apiClient.dio.put('/api/maintenance/$id/approve');
      return true;
    } catch (e) {
      return false;
    }
  }
}
