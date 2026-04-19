import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/security/security_utils.dart';
import '../../../core/session/app_session.dart';

class SendConfirmationView extends StatefulWidget {
  final Map<String, dynamic> transferData;

  const SendConfirmationView({super.key, required this.transferData});

  @override
  State<SendConfirmationView> createState() => _SendConfirmationViewState();
}

class _SendConfirmationViewState extends State<SendConfirmationView> {
  bool _showMoreDetails = false;

  @override
  Widget build(BuildContext context) {
    final amountStr = widget.transferData['amount']?.toString() ?? '0.00';
    final amount = double.tryParse(amountStr) ?? 0.0;
    final fees = 0.5;
    final total = amount + fees;

    final recipient = SecurityUtils.sanitizeInput(
      widget.transferData['recipient']?.toString() ?? 'N/A',
    );
    final type = SecurityUtils.sanitizeInput(
      widget.transferData['type']?.toString() ?? 'Unknown',
    );
    final reason = SecurityUtils.sanitizeInput(
      widget.transferData['reason']?.toString() ?? 'Living Expenses',
    );
    final notes = SecurityUtils.sanitizeInput(
      widget.transferData['notes']?.toString() ?? '',
    );
    final recipientName = SecurityUtils.sanitizeInput(
      widget.transferData['recipientName']?.toString() ?? 'Unknown',
    );

    final session = context.watch<AppSession>();
    final fromBank = session.selectedBank.isNotEmpty
        ? session.selectedBank
        : 'National Bank of Egypt';
    final fromHandle = session.phoneNumber.isNotEmpty
        ? '${session.phoneNumber}@instapay'
        : 'my_account@instapay';

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF6F00FF),
              Color(0xFF8B22FF),
              Color(0xFF380088),
            ],
            stops: [0.0, 0.4, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              bottom: -50,
              left: -50,
              child: Container(
                width: 350,
                height: 350,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF8C42).withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  _buildAppBar(context),
                  const SizedBox(height: 20),

                  Text(
                    "$amountStr EGP",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    "Transfer Amount",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),

                  const SizedBox(height: 24),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: const [
                                  Text("Fees",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13)),
                                  SizedBox(width: 6),
                                  Icon(Icons.info_outline,
                                      color: Colors.white, size: 14),
                                ],
                              ),
                              Text("$fees EGP",
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            height: 1,
                            color: Colors.white.withOpacity(0.2),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Total Amount",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold)),
                              Text("$total EGP",
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Column(
                          children: [
                            _buildFromCard(fromBank, fromHandle),
                            const SizedBox(height: 16),
                            _buildToCard(recipient, type, recipientName),
                          ],
                        ),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.keyboard_double_arrow_down_rounded,
                            color: Color(0xFFFF8C42),
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.4),
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(Icons.arrow_back,
                                color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),

                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              final data = Map<String, dynamic>.from(widget.transferData);

                              // ✅ KEEP SAME KEYS FOR BACKEND
                              data['amount'] = amount; // already double
                              data['total'] = total;

                              context.push('/pin_entry', extra: data);
                            },
                            child: Container(
                              height: 54,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                    BorderRadius.circular(16),
                              ),
                              child: const Center(
                                child: Text(
                                  "Confirm",
                                  style: TextStyle(
                                    color: Color(0xFF6F00FF),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.keyboard_arrow_left,
                  color: Colors.black,
                  size: 24,
                ),
              ),
            ),
          ),
          const Text(
            "Send Money",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFromCard(String bankName, String handle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44, // Match exact layout width
            height: 44, // Match accurate UI scaling
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Icon(
              Icons.account_balance,
              color: Colors.green.shade700,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "From",
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const SizedBox(height: 2),
                Text(
                  handle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  bankName,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToCard(String recipient, String type, String recipientName) {
    IconData iconData = Icons.phone_iphone;
    Color iconColor = const Color(0xFFFF8C42);
    Color bgColor = const Color(0xFFFF8C42).withOpacity(0.15);

    if (type == 'Bank' || type == 'Card') {
      iconData = Icons.account_balance;
    } else if (type == 'Wallet') {
      iconData = Icons.account_balance_wallet;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(iconData, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type == 'Wallet' ? 'To Wallet' : 'To Instapay',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const SizedBox(height: 2),
                Text(
                  recipientName,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  recipient,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
