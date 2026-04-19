import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/services/instapay_api.dart';
import '../../../core/session/app_session.dart';

class OtpViewModel extends ChangeNotifier {
  String otp = "";
  int secondsRemaining = 60;
  bool canResend = false;
  bool isLoading = false;

  Timer? _timer;

  OtpViewModel() {
    startTimer();
  }

  /// Start OTP expiry timer
  void startTimer() {
    secondsRemaining = 60;
    canResend = false;

    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining > 0) {
        secondsRemaining--;
      } else {
        canResend = true;
        timer.cancel();
      }
      notifyListeners();
    });
  }

  /// Update OTP input
  void updateOtp(String value) {
    otp = value;
  }

  /// Validate OTP
  bool validate() {
    return otp.length == 6;
  }

  Future<bool> verifyOtp(AppSession session) async {
    if (!validate()) return false;

    isLoading = true;
    notifyListeners();

    try {
      final p = session.phoneNumber;
      final phone11 = p.length == 10 && !p.startsWith('0') ? '0$p' : p;
      await InstapayApi.verifyPhoneOtp(phone11Digits: phone11, otpCode: otp);
      return true;
    } on InstapayApiException {
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// 🔐 Resend OTP
  void resendOtp() {
    startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}