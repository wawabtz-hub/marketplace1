import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/currency_formatter.dart';
import '../features/marketplace/product/domain/entities/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;
  final bool showAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
    this.showAddToCart = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImage(),
                  if (!product.isAvailable || product.stockQuantity == 0)
                    _buildOutOfStockOverlay(theme),
                ],
              ),
            ),
            // Product Info (compact)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    CurrencyFormatter.format(product.price, product.currency),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            // Add to Cart Button
            if (showAddToCart && product.isAvailable)
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: theme.colorScheme.primaryContainer,
                  child: InkWell(
                    onTap: product.stockQuantity > 0 ? onAddToCart : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_shopping_cart, size: 14, color: theme.colorScheme.onPrimaryContainer),
                          const SizedBox(width: 4),
                          Text('Add to Cart', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (product.imageUrls.isEmpty) {
      return Container(color: Colors.grey[200], child: const Icon(Icons.image_not_supported, size: 36, color: Colors.grey));
    }
    return CachedNetworkImage(
      imageUrl: product.imageUrls.first,
      cacheKey: '${product.id}_thumb',
      memCacheWidth: AppConstants.thumbnailWidth,
      memCacheHeight: AppConstants.thumbnailHeight,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(color: Colors.grey[100]),
      errorWidget: (context, url, error) => Container(color: Colors.grey[200], child: const Icon(Icons.broken_image, size: 36, color: Colors.grey)),
      fadeInDuration: const Duration(milliseconds: 200),
    );
  }

  Widget _buildOutOfStockOverlay(ThemeData theme) {
    return Container(
      color: Colors.black45,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: theme.colorScheme.error, borderRadius: BorderRadius.circular(6)),
          child: Text('Out of Stock', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onError, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}