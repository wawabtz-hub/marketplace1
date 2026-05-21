import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/wallet_repository.dart';

final walletRepositoryProvider = Provider((ref) {
  return WalletRepository();
});

final walletProvider =
    FutureProvider<Map<String, dynamic>?>((ref) async {
  return ref.read(walletRepositoryProvider).fetchWallet();
});

final walletTransactionsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.read(walletRepositoryProvider).fetchTransactions();
});
