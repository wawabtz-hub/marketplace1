import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:weafrica_marketplace/src/core/network/supabase_database_datasource.dart';
import 'package:weafrica_marketplace/src/core/storage/supabase_storage_datasource.dart';
import 'package:weafrica_marketplace/src/core/utils/image_compressor.dart';
import '../../domain/entities/seller_product_state.dart';

final sellerProductNotifierProvider = StateNotifierProvider.autoDispose<SellerProductNotifier, SellerProductState>((ref) {
  return SellerProductNotifier(
    SupabaseDatabaseDataSource(dio: Dio()),
    SupabaseStorageDataSource(dio: Dio()),
  );
});

class SellerProductNotifier extends StateNotifier<SellerProductState> {
  final SupabaseDatabaseDataSource _supabase;
  final SupabaseStorageDataSource _storage;
  final ImagePicker _picker = ImagePicker();

  SellerProductNotifier(this._supabase, this._storage) : super(const SellerProductState.initial());

  void pickImages() async {
    final images = await _picker.pickMultiImage(imageQuality: 70, limit: 5);
    if (images.isNotEmpty) {
      state = state.copyWith(selectedImages: images);
    }
  }

  void removeImage(int index) {
    final images = [...state.selectedImages];
    images.removeAt(index);
    state = state.copyWith(selectedImages: images);
  }

  void updateField(SellerProductField field, String value) {
    switch (field) {
      case SellerProductField.name:
        state = state.copyWith(name: value);
        break;
      case SellerProductField.description:
        state = state.copyWith(description: value);
        break;
      case SellerProductField.price:
        state = state.copyWith(price: double.tryParse(value) ?? 0);
        break;
      case SellerProductField.category:
        state = state.copyWith(category: value);
        break;
      case SellerProductField.stock:
        state = state.copyWith(stockQuantity: int.tryParse(value) ?? 1);
        break;
      case SellerProductField.location:
        state = state.copyWith(location: value);
        break;
    }
  }

  Future<bool> submit(String sellerId, String sellerName) async {
    if (state.name.isEmpty || state.description.isEmpty || state.price <= 0) {
      state = state.copyWith(error: 'Please fill in all required fields');
      return false;
    }

    state = state.copyWith(isSubmitting: true, error: null);

    try {
      // 1. Compress images
      final compressed = await ImageCompressor.compressMultiple(state.selectedImages);

      // 2. Upload to Supabase Storage
      // First create a temporary product to get an ID
      final tempId = DateTime.now().millisecondsSinceEpoch.toString();
      final imageUrls = <String>[];
      for (int i = 0; i < compressed.length; i++) {
        final url = await _storage.uploadImage(compressed[i], productId: tempId, index: i);
        imageUrls.add(url);
      }

      // 3. Save product to Supabase
      final row = await _supabase.insert('products', {
        'name': state.name,
        'description': state.description,
        'price': state.price,
        'currency': 'KES',
        'image_urls': imageUrls,
        'category_id': state.category.isNotEmpty ? state.category : 'electronics',
        'category_name': state.category,
        'seller_id': sellerId,
        'seller_name': sellerName,
        'stock_quantity': state.stockQuantity,
        'location': state.location.isEmpty ? null : state.location,
        'country_code': 'KE',
        'is_available': false, // Requires admin approval
        'moderation_status': 'pending',
        'review_count': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      state = state.copyWith(isSubmitting: false, isSuccess: true, uploadedProductId: row['id']);
      return true;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: 'Upload failed: $e');
      return false;
    }
  }
}