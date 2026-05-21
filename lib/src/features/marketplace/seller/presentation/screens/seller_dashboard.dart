import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weafrica_marketplace/src/core/constants/app_constants.dart';
import 'package:weafrica_marketplace/src/features/marketplace/auth/presentation/providers/auth_provider.dart';
import 'package:weafrica_marketplace/src/features/marketplace/product/presentation/providers/product_provider.dart';

class SellerDashboardScreen extends ConsumerWidget {
  const SellerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(leading: BackButton(), 
        title: const Text('Seller Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Add Product',
            onPressed: () {
              context.go('/seller/add-product');
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              ref.read(authNotifierProvider.notifier).signOut();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome, ${user?.displayName ?? 'Seller'}', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('Manage your products and orders', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Quick Actions', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _buildActionCard(context, icon: Icons.add_photo_alternate, label: 'Add Product',
              onTap: () => context.go('/seller/add-product'))),
            const SizedBox(width: 12),
            Expanded(child: _buildActionCard(context, icon: Icons.inventory, label: 'My Products', onTap: () => context.go('/seller'))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _buildActionCard(context, icon: Icons.receipt_long, label: 'Orders', onTap: () => context.go('/orders'))),
            const SizedBox(width: 12),
            Expanded(child: _buildActionCard(context, icon: Icons.analytics, label: 'Analytics', onTap: () => context.go('/seller'))),
          ]),
          const SizedBox(height: 24),
          Text('Recent Orders', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(children: [
                  Icon(Icons.inbox, size: 48, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 8),
                  Text('No orders yet', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Icon(icon, size: 32, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text(label, style: theme.textTheme.labelLarge),
          ]),
        ),
      ),
    );
  }
}