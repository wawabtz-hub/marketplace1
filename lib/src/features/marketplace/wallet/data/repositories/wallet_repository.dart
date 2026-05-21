import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../../core/network/supabase_database_datasource.dart';

class WalletRepository {
  final SupabaseDatabaseDataSource _database =
      SupabaseDatabaseDataSource(dio: Dio());

  Future<Map<String, dynamic>?> fetchWallet() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final wallets = await _database.fetch(
      'seller_wallets',
      filters: {
        'user_id': 'eq.${user.uid}',
      },
      limit: 1,
    );

    if (wallets.isEmpty) return null;
    return wallets.first;
  }

  Future<List<Map<String, dynamic>>> fetchTransactions() async {
    final wallet = await fetchWallet();
    if (wallet == null) return [];

    final walletId = wallet['id'];

    return _database.fetch(
      'wallet_transactions',
      filters: {
        'wallet_id': 'eq.$walletId',
      },
      orderBy: 'created_at.desc',
      limit: 50,
    );
  }
}
