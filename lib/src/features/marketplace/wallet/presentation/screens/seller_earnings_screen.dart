import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SellerEarningsScreen extends StatelessWidget {
  const SellerEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(), title: const Text('Seller Earnings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(child: ListTile(leading: Icon(Icons.account_balance_wallet), title: Text('Available Earnings'), subtitle: Text('Money ready for withdrawal.'))),
          Card(child: ListTile(leading: Icon(Icons.hourglass_top), title: Text('Pending Earnings'), subtitle: Text('Money waiting for order completion.'))),
          Card(child: ListTile(onTap: () => context.push('/withdraw'), leading: Icon(Icons.payments), title: Text('Withdraw'), subtitle: Text('Withdraw to mobile money or bank.'))),
        ],
      ),
    );
  }
}
