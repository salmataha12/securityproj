import 'package:flutter/material.dart';

import '../../../core/services/instapay_api.dart';
import '../../../core/services/secure_storage_service.dart';
import '../../../core/session/app_session.dart';

class CreateAccountViewModel extends ChangeNotifier {
  String name = "";
  String pin = "";
  bool isChecked = false;
  bool isLoading = false;

  bool isPinHidden = true;

  void togglePinVisibility() {
    isPinHidden = !isPinHidden;
    notifyListeners();
  }

  void updateName(String value) {
    // Sanitize input
    name = value.trim().replaceAll(RegExp(r'[<>]'), '');
  }

  void updatePin(String value) {
    pin = value.replaceAll(RegExp(r'[^\d]'), '');
    notifyListeners(); // 🔥 important to update UI instantly
  }

  void toggleCheck(bool? value) {
    isChecked = value ?? false;
    notifyListeners();
  }

  /// 🔥 NEW: Strong PIN validation
  bool isStrongPin() {
    if (pin.length != 6) return false;

    // ❌ all same digits (111111)
    if (RegExp(r'^(\d)\1{5}$').hasMatch(pin)) return false;

    // ❌ sequential patterns
    if (pin == "123456" || pin == "654321") return false;

    return true;
  }

  /// 🔥 UPDATED validation (used for button enabling)
  bool validate() {
    return name.isNotEmpty && isChecked && pin.length == 6;
    // NOTE: strong pin is checked separately in UI (better UX)
  }

  Future<bool> register(AppSession session) async {
    if (!validate()) return false;

    isLoading = true;
    notifyListeners();

    try {
      final p = session.phoneNumber;
      final phone11 = p.length == 10 && !p.startsWith('0') ? '0$p' : p;

      final token = await InstapayApi.register(
        username: name.trim(),
        password: pin,
        phone11Digits: phone11,
      );

      await SecureStorageService.savePin(pin);

      await session.login(token, validFor: const Duration(hours: 1));

      return true;
    } on InstapayApiException {
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
