import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';

class SupplyService {
  final ApiClient _apiClient;

  SupplyService(this._apiClient);

  // Fungsi Kirim Permintaan (Sesuai Endpoint POST /api/supply)
  Future<bool> createSupplyRequest({
    required String department,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      /* Format JSON yang diharapkan Backend (sesuai models.go):
       {
         "department": "DECK",
         "items": [
           {
             "item_name": "Cat Putih",
             "remaining_stock": 2,
             "requested_quantity": 10,
             "unit": "Pail"
           }
         ]
       }
      */

      final response = await _apiClient.dio.post(
        '/api/supply',
        data: {"department": department, "items": items},
      );

      return response.statusCode == 201;
    } on DioException catch (e) {
      print("Gagal Kirim Supply: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Error Lain: $e");
      return false;
    }
  }
}
