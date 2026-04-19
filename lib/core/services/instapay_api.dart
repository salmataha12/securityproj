import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_client.dart';

class InstapayApiException implements Exception {
  InstapayApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Typed helpers for the Flask backend.
class InstapayApi {
  static Map<String, dynamic> _decodeObject(http.Response res) {
    if (res.body.isEmpty) return {};
    final decoded = jsonDecode(res.body);
    if (decoded is Map<String, dynamic>) return decoded;
    throw InstapayApiException('Unexpected response shape', statusCode: res.statusCode);
  }

  // REQUEST OTP
  static Future<String> requestPhoneOtp(String phone11Digits) async {
    final res = await ApiClient.post(
      '/request-phone-otp',
      body: {'phone_number': phone11Digits},
      sendAuth: false,
    );

    final map = _decodeObject(res);

    if (res.statusCode >= 200 && res.statusCode < 300 && map['otp'] != null) {
      return map['otp'].toString();
    }

    throw InstapayApiException(
      map['error']?.toString() ?? 'OTP request failed',
      statusCode: res.statusCode,
    );
  }

  // VERIFY OTP
  static Future<void> verifyPhoneOtp({
    required String phone11Digits,
    required String otpCode,
  }) async {
    final res = await ApiClient.post(
      '/verify-phone-otp',
      body: {'phone_number': phone11Digits, 'otp_code': otpCode},
      sendAuth: false,
    );

    final map = _decodeObject(res);

    if (res.statusCode >= 200 && res.statusCode < 300) return;

    throw InstapayApiException(
      map['error']?.toString() ?? 'Verification failed',
      statusCode: res.statusCode,
    );
  }

  // REGISTER
  static Future<String> register({
    required String username,
    required String password,
    required String phone11Digits,
    String role = 'user',
  }) async {
    final res = await ApiClient.post(
      '/register',
      body: {
        'username': username,
        'password': password,
        'phone_number': phone11Digits,
        'role': role,
      },
      sendAuth: false,
    );

    final map = _decodeObject(res);

    if (res.statusCode >= 200 && res.statusCode < 300 && map['token'] != null) {
      return map['token'] as String;
    }

    throw InstapayApiException(
      map['error']?.toString() ?? 'Registration failed',
      statusCode: res.statusCode,
    );
  }

  // LOGIN
  static Future<String> login({
    required String username,
    required String password,
    required String otpCode,
  }) async {
    final res = await ApiClient.post(
      '/login',
      body: {
        'username': username,
        'password': password,
        'otp_code': otpCode,
      },
      sendAuth: false,
    );

    final map = _decodeObject(res);

    if (res.statusCode >= 200 && res.statusCode < 300 && map['token'] != null) {
      return map['token'] as String;
    }

    throw InstapayApiException(
      map['error']?.toString() ?? 'Login failed',
      statusCode: res.statusCode,
    );
  }

  // SUBMIT PAYMENT / TRANSACTION
  static Future<void> submitPayment({
    required double amount,
    required String description,
    required String phone11Digits,
    required String receiverPhone11,
    required String otpOrPin,
    String? sensitiveInfo,
  }) async {
    final body = <String, dynamic>{
      'amount': amount,
      'description': description,
      'phone_number': phone11Digits,
      'receiver_phone': receiverPhone11,
      'otp_code': otpOrPin,
    };

    if (sensitiveInfo != null) body['sensitive_info'] = sensitiveInfo;

    final res = await ApiClient.post('/pay', body: body, sendAuth: true);

    final map = _decodeObject(res);

    if (res.statusCode >= 200 && res.statusCode < 300) return;

    throw InstapayApiException(
      map['error']?.toString() ?? 'Payment failed',
      statusCode: res.statusCode,
    );
  }

  // GET TRANSACTIONS
  static Future<List<dynamic>> getTransactions() async {
    final res = await ApiClient.get('/get-transactions');
    final decoded = jsonDecode(res.body);

    if (res.statusCode >= 200 && res.statusCode < 300) return decoded;

    throw InstapayApiException('Failed to load transactions');
  }
}