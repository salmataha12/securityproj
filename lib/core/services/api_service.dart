import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://10.0.2.2:5000";

  // =========================
  // GET USER PROFILE
  // =========================
  static Future<Map<String, dynamic>?> getProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print("PROFILE STATUS: ${response.statusCode}");
      print("PROFILE BODY: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return null;
    } catch (e) {
      print("API ERROR: $e");
      return null;
    }
  }

  // =========================
  // SEND MONEY
  // =========================
  static Future<bool> sendMoney({
    required String token,
    required String recipient,
    required String amount,
    required String type,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/send'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "recipient": recipient,
          "amount": amount,
          "type": type,
        }),
      );

      print("SEND STATUS: ${response.statusCode}");
      print("SEND BODY: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("SEND ERROR: $e");
      return false;
    }
  }

  // =========================
  // 🔥 GET TRANSACTIONS (NEW)
  // =========================
  static Future<List<dynamic>> getTransactions(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/transactions'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print("TX STATUS: ${response.statusCode}");
      print("TX BODY: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return [];
    } catch (e) {
      print("TX ERROR: $e");
      return [];
    }
  }
}