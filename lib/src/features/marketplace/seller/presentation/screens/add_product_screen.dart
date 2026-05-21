import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weafrica_marketplace/src/core/constants/app_constants.dart';
import 'package:weafrica_marketplace/src/shared_widgets/loading_button.dart';
import 'package:weafrica_marketplace/src/features/marketplace/auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/seller_product_state.dart';
import '../providers/seller_product_provider.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _categoryCtrl.dispose();
    _stockCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notifier = ref.read(sellerProductNotifierProvider.notifier);
    final user = ref.watch(currentUserProvider);

    ref.listen<SellerProductState>(sellerProductNotifierProvider, (prev, next) {
      if (next.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Product submitted! Pending admin approval.'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.go('/seller');
      }
    });

    final state = ref.watch(sellerProductNotifierProvider);

    return Scaffold(
      appBar: AppBar(leading: BackButton(), title: const Text('Add Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(labelText: 'Product Name *', hintText: 'e.g. Nike Air Max', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            onChanged: (v) => notifier.updateField(SellerProductField.name, v),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descCtrl, maxLines: 3,
            decoration: InputDecoration(labelText: 'Description *', hintText: 'Describe your product...', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            onChanged: (v) => notifier.updateField(SellerProductField.description, v),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(flex: 3, child: TextField(controller: _priceCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Price *', prefixText: 'MWK ', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), onChanged: (v) => notifier.updateField(SellerProductField.price, v))),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: TextField(controller: _categoryCtrl, decoration: InputDecoration(labelText: 'Category', hintText: 'Electronics', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), onChanged: (v) => notifier.updateField(SellerProductField.category, v))),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: TextField(controller: _stockCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Stock', hintText: '1', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), onChanged: (v) => notifier.updateField(SellerProductField.stock, v))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: _locationCtrl, decoration: InputDecoration(labelText: 'Location', hintText: 'Lilongwe', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), onChanged: (v) => notifier.updateField(SellerProductField.location, v))),
          ]),
          const SizedBox(height: 24),
          Text('Product Images', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          if (state.selectedImages.isEmpty)
            _buildImagePicker(theme, notifier)
          else
            _buildImageGrid(theme, state, notifier),
          const SizedBox(height: 8),
          Text('${state.selectedImages.length}/5 images selected', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 24),
          if (state.error != null)
            Container(
              padding: const EdgeInsets.all(12), margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(color: theme.colorScheme.errorContainer, borderRadius: BorderRadius.circular(12)),
              child: Text(state.error!, style: TextStyle(color: theme.colorScheme.error)),
            ),
          LoadingButton(
            isLoading: state.isSubmitting,
            onPressed: () => notifier.submit(user?.uid ?? '', user?.displayName ?? 'Seller'),
            label: 'Submit Product',
            icon: Icons.cloud_upload,
          ),
        ]),
      ),
    );
  }

  Widget _buildImagePicker(ThemeData theme, SellerProductNotifier notifier) {
    return InkWell(
      onTap: () => notifier.pickImages(),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 120,
        decoration: BoxDecoration(border: Border.all(color: theme.colorScheme.outline, width: 1.5), borderRadius: BorderRadius.circular(12), color: theme.colorScheme.surfaceContainerHighest),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.add_photo_alternate, size: 40, color: theme.colorScheme.primary),
          const SizedBox(height: 8),
          Text('Tap to add images', style: theme.textTheme.bodyMedium),
        ]),
      ),
    );
  }

  Widget _buildImageGrid(ThemeData theme, SellerProductState state, SellerProductNotifier notifier) {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: state.selectedImages.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == state.selectedImages.length) {
            return InkWell(
              onTap: () => notifier.pickImages(),
              borderRadius: BorderRadius.circular(12),
              child: Container(width: 100, decoration: BoxDecoration(border: Border.all(color: theme.colorScheme.outline), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.add, color: theme.colorScheme.primary, size: 32)),
            );
          }
          final image = state.selectedImages[index];
          return Stack(clipBehavior: Clip.none, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(image.path, width: 100, height: 100, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(width: 100, height: 100, color: Colors.grey[300], child: const Icon(Icons.image)),
              ),
            ),
            Positioned(top: -4, right: -4, child: InkWell(
              onTap: () => notifier.removeImage(index),
              child: Container(width: 24, height: 24, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(blurRadius: 4, color: Colors.black26)]), child: Icon(Icons.close, size: 14, color: Colors.red.shade400)),
            )),
          ]);
        },
      ),
    );
  }
}