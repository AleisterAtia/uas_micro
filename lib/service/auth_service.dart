import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_service.dart';

class AuthService {
  // LOGIN: Simpan Role juga
  Future<bool> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.authServiceUrl}/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"username": username, "password": password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        SharedPreferences prefs = await SharedPreferences.getInstance();

        await prefs.setString('token', data['token']);
        await prefs.setString('username', data['username']);
        await prefs.setString('fullName', data['fullName'] ?? "");

        // SIMPAN ROLE (Penting!)
        await prefs.setString('role', data['role']);

        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Login Error: $e");
      return false;
    }
  }

  // REGISTER: Kirim Role ke Backend
  Future<bool> register(
    String username,
    String password,
    String fullName,
    String role,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.authServiceUrl}/register'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": username,
          "password": password,
          "fullName": fullName,
          "role": role, // Kirim role yang dipilih (admin/pengunjung)
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Helper untuk mengambil role saat ini
  Future<String?> getRole() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('role');
  }
}
