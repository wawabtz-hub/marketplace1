import 'package:image_picker/image_picker.dart';

enum SellerProductField { name, description, price, category, stock, location }

class SellerProductState {
  final String name;
  final String description;
  final double price;
  final String category;
  final int stockQuantity;
  final String location;
  final List<XFile> selectedImages;
  final bool isSubmitting;
  final bool isSuccess;
  final String? error;
  final String? uploadedProductId;

  const SellerProductState({
    this.name = '',
    this.description = '',
    this.price = 0,
    this.category = '',
    this.stockQuantity = 1,
    this.location = '',
    this.selectedImages = const [],
    this.isSubmitting = false,
    this.isSuccess = false,
    this.error,
    this.uploadedProductId,
  });

  const SellerProductState.initial()
      : name = '',
        description = '',
        price = 0,
        category = '',
        stockQuantity = 1,
        location = '',
        selectedImages = const [],
        isSubmitting = false,
        isSuccess = false,
        error = null,
        uploadedProductId = null;

  SellerProductState copyWith({
    String? name,
    String? description,
    double? price,
    String? category,
    int? stockQuantity,
    String? location,
    List<XFile>? selectedImages,
    bool? isSubmitting,
    bool? isSuccess,
    String? error,
    String? uploadedProductId,
  }) {
    return SellerProductState(
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      location: location ?? this.location,
      selectedImages: selectedImages ?? this.selectedImages,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSuccess: isSuccess ?? this.isSuccess,
      error: error,
      uploadedProductId: uploadedProductId ?? this.uploadedProductId,
    );
  }
}