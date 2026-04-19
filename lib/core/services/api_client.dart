import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'secure_storage_service.dart';

/// API client for Flutter frontend.
/// Works with Flask backend running at http://127.0.0.1:5000 or Android emulator 10.0.2.2:5000
class ApiClient {
  /// Base URL of the backend
  static String get baseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) {
      return fromEnv.replaceAll(RegExp(r'/$'), '');
    }

    if (kIsWeb) {
      return 'http://127.0.0.1:5000';
    }

    if (!kReleaseMode) {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          return 'http://10.0.2.2:5000';
        default:
          return 'http://127.0.0.1:5000';
      }
    }

    throw StateError(
      'Release build requires API_BASE_URL. Example: flutter build apk --dart-define=API_BASE_URL=https://your.api',
    );
  }

  static final http.Client _client = http.Client();

  /// In release builds, only HTTPS is allowed unless explicitly allowed
  static bool get _httpsEnforced {
    const allow = String.fromEnvironment('ALLOW_INSECURE_HTTP');
    if (allow == '1') return false;
    if (kDebugMode) return false;
    return true;
  }

  static void _ensureTransport() {
    if (!_httpsEnforced) return;
    if (!baseUrl.startsWith('https://')) {
      throw Exception('Only HTTPS is allowed in release builds (set API_BASE_URL).');
    }
  }

  /// Build headers for requests
  static Future<Map<String, String>> _buildHeaders({bool sendAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (sendAuth) {
      final token = await SecureStorageService.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  /// GET request
  static Future<http.Response> get(String endpoint, {bool sendAuth = true}) async {
    _ensureTransport();
    final headers = await _buildHeaders(sendAuth: sendAuth);
    final uri = Uri.parse('${baseUrl}${endpoint.startsWith('/') ? endpoint : '/$endpoint'}');
    return _client.get(uri, headers: headers);
  }

  /// POST request
  static Future<http.Response> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool sendAuth = true,
  }) async {
    _ensureTransport();
    final headers = await _buildHeaders(sendAuth: sendAuth);
    final uri = Uri.parse('${baseUrl}${endpoint.startsWith('/') ? endpoint : '/$endpoint'}');
    return _client.post(
      uri,
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );
  }

  /// PUT request
  static Future<http.Response> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool sendAuth = true,
  }) async {
    _ensureTransport();
    final headers = await _buildHeaders(sendAuth: sendAuth);
    final uri = Uri.parse('${baseUrl}${endpoint.startsWith('/') ? endpoint : '/$endpoint'}');
    return _client.put(
      uri,
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );
  }
}