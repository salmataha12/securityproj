import 'package:flutter/material.dart';
import '../../../core/services/api_service.dart';

class HomeViewModel extends ChangeNotifier {

  // =========================
  // REAL USER DATA (from backend)
  // =========================
  String userName = "";
  String account = "";
  String accountType = "";

  // =========================
  // TRANSACTIONS (NOW FROM BACKEND)
  // =========================
  List<Map<String, dynamic>> transactions = [];

  bool isLoading = false;

  // =========================
  // LOAD DATA FROM SESSION + BACKEND
  // =========================
  Future<void> loadFromSession(dynamic session) async {
    // ✅ USER DATA
    userName = session.username ?? "";
    account = "${session.username ?? ""}@instapay";
    accountType = "${session.bank ?? ""} ${session.card ?? ""}";

    // 🔥 FETCH TRANSACTIONS FROM BACKEND
    isLoading = true;
    notifyListeners();

    try {
      final data = await ApiService.getTransactions(session.token);

      transactions = data.map<Map<String, dynamic>>((t) {
        return {
          "amount": "${t["amount"]} EGP",
          "name": t["recipient"] ?? "Unknown",
          "maskedName": t["recipient"] ?? "Unknown",
          "type": t["type"] ?? "Send Money",
          "date": t["date"] ?? "",
          "status": t["status"] ?? "Successful",
        };
      }).toList();

    } catch (e) {
      print("HOME ERROR: $e");
      transactions = [];
    }

    isLoading = false;
    notifyListeners();
  }

  // =========================
  // GREETING
  // =========================
  String getGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return "Good Morning";
    } else if (hour >= 12 && hour < 17) {
      return "Good Afternoon";
    } else if (hour >= 17 && hour < 21) {
      return "Good Evening";
    } else {
      return "Good Night";
    }
  }

  // =========================
  // SERVICES
  // =========================
  final List<Map<String, dynamic>> services = [
    {"title": "Send Money", "icon": Icons.send},
    {"title": "Collect Money", "icon": Icons.download},
    {"title": "Bill Payment", "icon": Icons.receipt},
    {"title": "Donations", "icon": Icons.volunteer_activism},
    {"title": "Manage Accounts", "icon": Icons.account_balance},
    {"title": "Transactions History", "icon": Icons.history},
  ];
}