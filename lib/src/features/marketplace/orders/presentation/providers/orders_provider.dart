import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/orders_repository.dart';

final ordersRepositoryProvider = Provider((ref) {
  return OrdersRepository();
});

final buyerOrdersProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.read(ordersRepositoryProvider).fetchBuyerOrders();
});

final sellerOrdersProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.read(ordersRepositoryProvider).fetchSellerOrders();
});
