import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/saved_items_provider.dart';

class SavedItemsScreen extends ConsumerWidget {
  const SavedItemsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedAsync = ref.watch(savedItemsProvider);

    return Scaffold(
      appBar: AppBar(leading: BackButton(), title: const Text('Saved Items')),
      body: savedAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Failed to load saved items: $error')),
        data: (items) {
          if (items.isEmpty) {
            return const _EmptySavedItems();
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(savedItemsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, index) => _SavedItemTile(item: items[index]),
            ),
          );
        },
      ),
    );
  }
}

class _SavedItemTile extends StatelessWidget {
  final Map<String, dynamic> item;

  const _SavedItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final name = item['product_name']?.toString() ?? 'Saved product';
    final seller = item['seller_name']?.toString() ?? 'Seller';
    final price = item['price']?.toString() ?? '0';
    final currency = item['currency']?.toString() ?? 'MWK';
    final image = item['product_image']?.toString();

    return Card(
      child: ListTile(
        leading: image == null || image.isEmpty
            ? const Icon(Icons.favorite)
            : ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(image, width: 48, height: 48, fit: BoxFit.cover),
              ),
        title: Text(name),
        subtitle: Text('$seller · $currency $price'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _EmptySavedItems extends StatelessWidget {
  const _EmptySavedItems();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border, size: 72, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text('No saved items yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Products you save will appear here.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
