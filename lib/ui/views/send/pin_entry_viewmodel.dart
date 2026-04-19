import 'package:flutter/material.dart';

import '../../../core/services/secure_storage_service.dart';
import '../../../core/session/app_session.dart';

class PinEntryViewModel extends ChangeNotifier {
  String pin = '';
  bool obscurePin = true;
  bool isLoading = false;
  String? error;

  void addDigit(String d) {
    if (pin.length < 6) {
      pin += d;
      error = null;
      notifyListeners();
    }
  }

  void removeDigit() {
    if (pin.isNotEmpty) {
      pin = pin.substring(0, pin.length - 1);
      error = null;
      notifyListeners();
    }
  }

  void toggleVisibility() {
    obscurePin = !obscurePin;
    notifyListeners();
  }

  // =========================
  // 🔥 MODIFIED VERIFY (NO BACKEND CALL)
  // =========================
  Future<bool> verify({
    required Map<String, dynamic> transferData,
    required AppSession session,
  }) async {
    if (pin.length < 6) {
      error = 'PIN must be 6 digits';
      notifyListeners();
      return false;
    }

    isLoading = true;
    error = null;
    notifyListeners();

    // 🔥 ONLY LOCAL PIN CHECK
    final savedPin = await SecureStorageService.getPin();

    await Future.delayed(const Duration(milliseconds: 600));

    isLoading = false;

    if (savedPin == pin) {
      pin = '';
      notifyListeners();
      return true;
    }

    error = 'Incorrect PIN. Try again.';
    pin = '';
    notifyListeners();
    return false;
  }
}