import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tugaspaamodul6/config/api_config.dart';
import 'package:tugaspaamodul6/models/booking_model.dart';
import 'package:tugaspaamodul6/services/auth_service.dart';

class BookingService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<BookingModel> createBooking(BookingModel booking) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}');
    final headers = await _authHeaders();

    final response = await http.post(
      url,
      headers: headers,
      body: json.encode(booking.toJson()),
    );

    final body = json.decode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return BookingModel.fromJson(body['data']['booking']);
    } else {
      throw Exception(body['message'] ?? 'Gagal membuat pemesanan');
    }
  }

  // Mengambil daftar pesanan pengguna yang sedang login
  static Future<List<BookingModel>> getMyBookings() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}');
    final headers = await _authHeaders();

    final response = await http.get(url, headers: headers);
    final body = json.decode(response.body);

    if (response.statusCode == 200) {
      final data = body['data'];
      final List<dynamic> bookingsJson = data['bookings'] ?? [];
      return bookingsJson.map((json) => BookingModel.fromJson(json)).toList();
    } else {
      throw Exception(body['message'] ?? 'Gagal mengambil riwayat pesanan');
    }
  }

  // Khusus Admin
  static Future<List<BookingModel>> getAllBookings() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}');
    final headers = await _authHeaders();

    final response = await http.get(url, headers: headers);
    final body = json.decode(response.body);

    if (response.statusCode == 200) {
      final data = body['data'];
      final List<dynamic> bookingsJson = data['bookings'] ?? [];
      return bookingsJson.map((json) => BookingModel.fromJson(json)).toList();
    } else {
      throw Exception(body['message'] ?? 'Gagal mengambil semua pesanan');
    }
  }

  static Future<void> updateBookingStatus(String id, String status) async {
    String actionEndpoint = '';
    if (status == 'confirmed') actionEndpoint = '/confirm';
    else if (status == 'completed') actionEndpoint = '/complete';
    else if (status == 'cancelled') actionEndpoint = '/cancel';
    else throw Exception('Aksi status tidak didukung API');

    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id$actionEndpoint');
    final headers = await _authHeaders();

    final response = await http.put(
      url,
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      final body = json.decode(response.body);
      throw Exception(body['message'] ?? 'Gagal mengubah status pesanan');
    }
  }
}
