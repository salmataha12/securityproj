import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/secure_storage_service.dart';
import '../services/api_service.dart';

class AppSession extends ChangeNotifier {
  String phoneNumber = "";
  String selectedBank = "";
  bool isAuthenticated = false;

  String? token;
  DateTime? tokenExpiry;

  // 🔥 PROFILE DATA
  String username = "";
  String bank = "";
  String card = "";

  final List<Map<String, String>> _savedBills = [];
  List<Map<String, String>> get savedBills => _savedBills;

  // 🔥 ✅ FIX: REMOVE HARDCODED DATA
  List<Map<String, dynamic>> _transactions = [];

  List<Map<String, dynamic>> get transactions => _transactions;

  // 🔥 OPTIONAL (LOCAL ADD AFTER SUCCESS)
  void addTransaction({
    required String amount,
    required String name,
    required String maskedName,
    required String type,
    required String status,
    required String date,
  }) {
    _transactions.insert(0, {
      'amount': amount,
      'name': name,
      'maskedName': maskedName,
      'type': type,
      'date': date,
      'status': status,
    });
    notifyListeners();
  }

  // =========================
  // 🔥 FETCH FROM BACKEND
  // =========================
  Future<void> fetchTransactions() async {
    if (token == null) return;

    try {
      final response = await http.get(
        Uri.parse("http://10.0.2.2:5000/transactions"),
        headers: {
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        _transactions = List<Map<String, dynamic>>.from(data);

        notifyListeners();
      } else {
        print("Fetch transactions failed: ${response.body}");
      }
    } catch (e) {
      print("Error fetching transactions: $e");
    }
  }

  // =========================
  // 🔥 PROFILE
  // =========================
  Future<void> loadProfile() async {
    if (token == null) return;

    final data = await ApiService.getProfile(token!);

    if (data != null) {
      username = data["username"] ?? "";
      bank = data["bank"] ?? "";
      card = data["card"] ?? "";

      notifyListeners();
    }
  }

  // =========================
  // SESSION INIT
  // =========================
  Future<void> initializeSession() async {
    final storedToken = await SecureStorageService.getToken();
    final expiry = await SecureStorageService.getTokenExpiry();

    if (storedToken != null &&
        storedToken.isNotEmpty &&
        expiry != null &&
        DateTime.now().isBefore(expiry)) {
      token = storedToken;
      isAuthenticated = true;
      tokenExpiry = expiry;

      await loadProfile();
      await fetchTransactions(); // 🔥 IMPORTANT

      notifyListeners();
      return;
    }

    await logout();
  }

  // =========================
  // LOGIN
  // =========================
  Future<void> login(
    String token, {
    Duration validFor = const Duration(minutes: 30),
  }) async {
    final expiryDate = DateTime.now().add(validFor);

    await SecureStorageService.saveToken(token);
    await SecureStorageService.saveTokenExpiry(expiryDate);

    this.token = token;
    isAuthenticated = true;
    tokenExpiry = expiryDate;

    await loadProfile();
    await fetchTransactions(); // 🔥 IMPORTANT

    notifyListeners();
  }

  // =========================
  // TOKEN ROTATION
  // =========================
  Future<void> rotateToken(
    String newToken, {
    Duration validFor = const Duration(minutes: 30),
  }) async {
    await login(newToken, validFor: validFor);
  }

  // =========================
  // LOGOUT
  // =========================
  Future<void> logout() async {
    await SecureStorageService.clearAll();

    phoneNumber = "";
    selectedBank = "";
    token = null;
    isAuthenticated = false;
    tokenExpiry = null;

    username = "";
    bank = "";
    card = "";

    _transactions = []; // 🔥 CLEAR DATA

    notifyListeners();
  }

  // =========================
  // HELPERS
  // =========================
  void setPhone(String phone) {
    phoneNumber = phone;
    notifyListeners();
  }

  void setBank(String bank) {
    selectedBank = bank;
    notifyListeners();
  }

  void clearTempData() {
    phoneNumber = "";
    selectedBank = "";
    notifyListeners();
  }

  void addBill(String name, String number, String provider, String type) {
    _savedBills.add({
      'name': name,
      'number': number,
      'provider': provider,
      'type': type,
    });
    notifyListeners();
  }
}