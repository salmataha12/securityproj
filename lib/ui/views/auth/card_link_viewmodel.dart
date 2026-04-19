import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CardLinkViewModel extends ChangeNotifier {
  String cardNumber = "";
  String pin = "";
  bool isLoading = false;
  bool isPinVisible = false;

  // =========================
  // INPUT HANDLING
  // =========================

  void addCardDigit(String digit) {
    if (cardNumber.length < 16) {
      cardNumber += digit;
      notifyListeners();
    }
  }

  void removeCardDigit() {
    if (cardNumber.isNotEmpty) {
      cardNumber = cardNumber.substring(0, cardNumber.length - 1);
      notifyListeners();
    }
  }

  void addPinDigit(String digit) {
    if (pin.length < 4) {
      pin += digit;
      notifyListeners();
    }
  }

  void removePinDigit() {
    if (pin.isNotEmpty) {
      pin = pin.substring(0, pin.length - 1);
      notifyListeners();
    }
  }

  void togglePinVisibility() {
    isPinVisible = !isPinVisible;
    notifyListeners();
  }

  // =========================
  // VALIDATION
  // =========================

  /// Luhn Algorithm
  bool isValidCard() {
    if (cardNumber.length != 16) return false;

    int sum = 0;
    bool alternate = false;

    for (int i = cardNumber.length - 1; i >= 0; i--) {
      int n = int.parse(cardNumber[i]);

      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }

      sum += n;
      alternate = !alternate;
    }

    return sum % 10 == 0;
  }

  bool isValidPin() {
    return pin.length == 4;
  }

  bool validate() {
    return isValidCard() && isValidPin();
  }

  // =========================
  // 🔥 BACKEND INTEGRATION
  // =========================

  Future<bool> submit(String token, String bank) async {
    if (!validate()) return false;

    isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:5000/link-bank'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "bank": bank,
          "card_number": cardNumber,
          "card_pin": pin,
        }),
      );

      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");

      if (response.statusCode == 200) {
        isLoading = false;
        notifyListeners();
        return true;
      } else {
        isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print("ERROR: $e");
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
}