import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

import '../../../core/session/app_session.dart';
import '../../../core/security/security_utils.dart';
import '../auth/biometric_view.dart';
import 'pin_entry_viewmodel.dart';

class PinEntryView extends StatelessWidget {
  final Map<String, dynamic> transferData;

  const PinEntryView({super.key, required this.transferData});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PinEntryViewModel(),
      child: _PinEntryBody(transferData: transferData),
    );
  }
}

class _PinEntryBody extends StatelessWidget {
  final Map<String, dynamic> transferData;

  const _PinEntryBody({required this.transferData});

  // 🔥 BACKEND CALL
  Future<bool> _sendTransaction(
      BuildContext context, Map<String, dynamic> data) async {
    final session = context.read<AppSession>();

    try {
      final response = await http.post(
        Uri.parse("http://10.0.2.2:5000/send"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer ${session.token}",
        },
        body: jsonEncode({
        "recipient": data['recipient'],   // ✅ FIXED
        "amount": data['amount'],         // ✅ already correct
        "type": data['type'],             // ✅ REQUIRED by backend
      }),
      );

      final res = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res["message"] ?? "Transaction failed"),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Server error"),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PinEntryViewModel>();
    final session = context.watch<AppSession>();
    final totalAmount = transferData['total'] ?? 0.0;

    final fromBank = session.selectedBank.isNotEmpty
        ? session.selectedBank
        : 'National Bank of Egypt';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ===== HEADER (UNCHANGED) =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.black87,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      fromBank,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Text(
                    "IPN",
                    style: TextStyle(
                      color: Color(0xFF6F00FF),
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      fontSize: 24,
                      letterSpacing: -1,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE0E0E0)),

            // ===== ACCOUNT INFO (UNCHANGED) =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Account Info",
                          style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold)),
                      SizedBox(height: 2),
                      Text("XXXXX0180",
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                      Text("SAVING",
                          style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text("Total Amount",
                          style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text("$totalAmount EGP",
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE0E0E0)),

            // ===== PIN UI (UNCHANGED) =====
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (vm.error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(vm.error!,
                            style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold)),
                      ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (index) {
                        bool hasValue = index < vm.pin.length;
                        return Container(
                          width: 45,
                          height: 50,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: hasValue
                                  ? const Color(0xFF6F00FF)
                                  : Colors.grey.shade400,
                            ),
                          ),
                          child: Center(
                            child: hasValue
                                ? Text(vm.obscurePin ? '•' : vm.pin[index])
                                : null,
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),

            // ===== KEYPAD =====
            if (vm.isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 60),
                child:
                    CircularProgressIndicator(color: Color(0xFF6F00FF)),
              )
            else
              Container(
                padding: const EdgeInsets.only(bottom: 24, top: 12),
                child: Column(
                  children: [
                    _buildRow(['1', '2', '3'], vm),
                    _buildRow(['4', '5', '6'], vm),
                    _buildRow(['7', '8', '9'], vm),
                    _buildRow(['<', '0', 'ENTER'], vm, context),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(
    List<String> keys,
    PinEntryViewModel vm, [
    BuildContext? context,
  ]) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((k) {
        return Expanded(
          child: InkWell(
            onTap: () async {
              if (k == '<') {
                vm.removeDigit();
              } else if (k == 'ENTER' && context != null) {
                final success = await vm.verify(
                  transferData: transferData,
                  session: context.read<AppSession>(),
                );

                if (success) {
                  final apiSuccess =
                      await _sendTransaction(context, transferData);

                  if (apiSuccess) {
                    context.push('/transfer_success',
                        extra: transferData);
                  }
                }
              } else {
                vm.addDigit(k);
              }
            },
            child: Center(
              child: k == 'ENTER'
                  ? const Text("ENTER")
                  : k == '<'
                      ? const Icon(Icons.backspace_outlined)
                      : Text(k),
            ),
          ),
        );
      }).toList(),
    );
  }
}