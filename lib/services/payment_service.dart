import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tugaspaamodul6/config/api_config.dart';
import 'package:tugaspaamodul6/models/payment_model.dart';
import 'package:tugaspaamodul6/services/auth_service.dart';

class PaymentService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<PaymentModel> createPayment(PaymentModel payment) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}');
    final headers = await _authHeaders();

    final response = await http.post(
      url,
      headers: headers,
      body: json.encode(payment.toJson()),
    );

    final body = json.decode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return PaymentModel.fromJson(body['data']['payment']);
    } else {
      throw Exception(body['message'] ?? 'Gagal membuat pembayaran');
    }
  }

  // Khusus Admin
  static Future<List<PaymentModel>> getAllPayments() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}');
    final headers = await _authHeaders();

    final response = await http.get(url, headers: headers);
    final body = json.decode(response.body);

    if (response.statusCode == 200) {
      final data = body['data'];
      final List<dynamic> paymentsJson = data['payments'] ?? [];
      return paymentsJson.map((json) => PaymentModel.fromJson(json)).toList();
    } else {
      throw Exception(body['message'] ?? 'Gagal mengambil semua pembayaran');
    }
  }

  static Future<void> updatePaymentStatus(String id, String status) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}/$id/verify');
    final headers = await _authHeaders();

    final response = await http.put(
      url,
      headers: headers,
      body: json.encode({'status': status}),
    );

    if (response.statusCode != 200) {
      final body = json.decode(response.body);
      throw Exception(body['message'] ?? 'Gagal mengubah status pembayaran');
    }
  }
}
