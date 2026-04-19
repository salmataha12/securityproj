import 'package:flutter/material.dart';
import '../../../core/session/app_session.dart';

class TransactionsViewModel extends ChangeNotifier {
  List<Map<String, dynamic>> transactions = [];

  void loadFromSession(AppSession session) {
    final backendTransactions = session.transactions;

    transactions = backendTransactions.map((tx) {
      final isSender = tx['sender'] == session.username;

      return {
        "amount": "${tx['amount']} EGP",

        // 👇 WHO TO SHOW
        "name": isSender
            ? tx['recipient'] ?? 'Unknown'
            : tx['sender'] ?? 'Unknown',

        // 👇 YOU CAN KEEP SAME NAME FOR NOW
        "maskedName": isSender
            ? tx['recipient'] ?? 'Unknown'
            : tx['sender'] ?? 'Unknown',

        // 👇 TYPE (VERY IMPORTANT)
        "type": isSender ? "Send Money" : "Received Money",

        "date": tx['date'] ?? '',
        "status": tx['status'] ?? 'Successful',
      };
    }).toList();

    notifyListeners();
  }
}