import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'home_viewmodel.dart';
import '../../widgets/transaction_tile.dart';
import '../../../core/session/app_session.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(),
      child: const _HomeBody(),
    );
  }
}

class _HomeBody extends StatefulWidget {
  const _HomeBody();

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      final session = context.read<AppSession>();
      final vm = context.read<HomeViewModel>();

      vm.loadFromSession(session);
      session.fetchTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final session = context.watch<AppSession>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SingleChildScrollView(
        child: Column(
          children: [

            /// ================= HEADER =================
            SizedBox(
              width: double.infinity,
              height: 160,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: double.infinity,
                    height: 160,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF7B2FF7),
                          Color(0xFF9B59F5),
                          Color(0xFFB06EF8),
                        ],
                      ),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(32),
                      ),
                    ),
                  ),

                  Positioned(
                    top: -30,
                    right: -20,
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B35).withOpacity(0.75),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                  Positioned(
                    top: -10,
                    right: 60,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF8C42).withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                  Positioned.fill(
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(vm.getGreeting(),
                                    style: const TextStyle(color: Colors.white70)),
                                const SizedBox(height: 5),
                                Text(vm.userName,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                            GestureDetector(
                              onTap: () => context.push('/transactions'),
                              child: const CircleAvatar(
                                backgroundColor: Colors.white24,
                                child: Icon(Icons.history, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// ================= PAY BILLS =================
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset(
                  'assets/images/pay_bills.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 15),

            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Colors.orange,
                shape: BoxShape.circle,
              ),
            ),

            const SizedBox(height: 20),

            /// ================= ACCOUNTS =================
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Accounts"),
                  Text("Manage", style: TextStyle(color: Colors.orange)),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.account_balance, color: Colors.orange),
                      const SizedBox(width: 10),
                      Expanded(child: Text(vm.account)),
                    ],
                  ),

                  const SizedBox(height: 5),

                  Text(
                    vm.accountType,
                    style: const TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: const [
                      _AccountAction(Icons.qr_code, "QR Code"),
                      _AccountAction(Icons.share, "Link"),
                      _AccountAction(Icons.account_balance_wallet, "Balance"),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Colors.orange,
                shape: BoxShape.circle,
              ),
            ),

            const SizedBox(height: 20),

            /// ================= SERVICES =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text("Services"),
                  Text("View All", style: TextStyle(color: Colors.orange)),
                ],
              ),
            ),

            const SizedBox(height: 15),

            GridView.builder(
              itemCount: vm.services.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 18,
                crossAxisSpacing: 18,
                childAspectRatio: 0.9,
              ),
              itemBuilder: (context, index) {
                final service = vm.services[index];

                return GestureDetector(
                  onTap: () {
                    final title = service["title"];
                    if (title == "Send Money") {
                      context.push('/send');
                    } else if (title == "Collect Money") {
                      context.push('/collect');
                    } else if (title == "Transactions History") {
                      context.push('/transactions');
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Icon(service["icon"], color: Colors.orange),
                        const SizedBox(height: 6),
                        Text(service["title"],
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            /// ================= LAST TRANSACTIONS =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Last Transactions",
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  GestureDetector(
                    onTap: () => context.push('/transactions'),
                    child: const Text("View All",
                        style: TextStyle(color: Colors.orange)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Builder(
              builder: (context) {
                final txs = session.transactions;

                if (txs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text("No transactions yet"),
                  );
                }

                final latest = txs.reversed.take(3).toList();

                return Column(
                  children: latest.map((tx) {
                    final isSender = tx['sender'] == session.username;

                    final mappedTx = {
                      "amount": "${tx['amount']} EGP",
                      "name": isSender ? tx['recipient'] : tx['sender'],
                      "maskedName": isSender ? tx['recipient'] : tx['sender'],
                      "type": isSender ? "Send Money" : "Received Money",
                      "date": tx['date'],
                      "status": tx['status'],
                    };

                    return TransactionTile(tx: mappedTx);
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

class _AccountAction extends StatelessWidget {
  final IconData icon;
  final String label;

  const _AccountAction(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.orange, size: 20),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}