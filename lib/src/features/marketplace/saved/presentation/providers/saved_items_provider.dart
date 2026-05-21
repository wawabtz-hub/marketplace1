import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/saved_items_repository.dart';

final savedItemsRepositoryProvider = Provider((ref) {
  return SavedItemsRepository();
});

final savedItemsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.read(savedItemsRepositoryProvider).fetchSavedItems();
});
