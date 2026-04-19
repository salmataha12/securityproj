import 'package:flutter/material.dart';

import '../../../core/services/instapay_api.dart';
import '../../../core/session/app_session.dart';

class SignupViewModel extends ChangeNotifier {
  int selectedSim = 1;
  bool isLoading = false;

  String phoneNumber = "";

  /// Select SIM
  void selectSim(int sim) {
    selectedSim = sim;
    notifyListeners();
  }

  /// Update phone number
  void updatePhone(String value) {
    phoneNumber = value.replaceAll(RegExp(r'[^\d]'), '');
  }

  /// Egyptian number validation
  bool isValidEgyptianNumber() {
    final regex = RegExp(r'^1[0125][0-9]{8}$');
    return regex.hasMatch(phoneNumber);
  }

  /// Validate all inputs
  bool validate() {
    return selectedSim != 0 && isValidEgyptianNumber();
  }

  ///  MODIFIED FUNCTION
  Future<String?> sendOTP(AppSession session) async {
    if (!validate()) return null;

    isLoading = true;
    notifyListeners();

    try {
      final phone11 = phoneNumber.length == 10 && !phoneNumber.startsWith('0')
          ? '0$phoneNumber'
          : phoneNumber;

      // ✅ GET OTP DIRECTLY
      final otp = await InstapayApi.requestPhoneOtp(phone11);

      session.setPhone(phoneNumber);

      return otp;
    } on InstapayApiException {
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
