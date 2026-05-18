import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tugaspaamodul6/config/api_config.dart';
import 'package:tugaspaamodul6/models/user_model.dart';
import 'package:tugaspaamodul6/services/auth_service.dart';

class UserService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<List<UserModel>> getAllUsers() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/users');
    final headers = await _authHeaders();

    final response = await http.get(url, headers: headers);
    final body = json.decode(response.body);

    if (response.statusCode == 200) {
      final data = body['data'];
      final List<dynamic> usersJson = data['users'] ?? [];
      return usersJson.map((json) => UserModel.fromJson(json)).toList();
    } else {
      throw Exception(body['message'] ?? 'Gagal mengambil data pengguna');
    }
  }

  static Future<void> updateUserStatus(String id, bool isActive) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/users/$id');
    final headers = await _authHeaders();

    final response = await http.put(
      url,
      headers: headers,
      body: json.encode({'isActive': isActive}),
    );

    if (response.statusCode != 200) {
      final body = json.decode(response.body);
      throw Exception(body['message'] ?? 'Gagal memperbarui status pengguna');
    }
  }
}
