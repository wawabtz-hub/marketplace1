import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../product/domain/entities/product.dart';

/// Cart item stored in Hive
class CartEntry {
  final String productId;
  final String name;
  final String image;
  final double price;
  final String currency;
  final String sellerId;
  final String sellerName;
  int quantity;
  final int maxQuantity;

  CartEntry({
    required this.productId,
    required this.name,
    required this.image,
    required this.price,
    required this.currency,
    required this.sellerId,
    required this.sellerName,
    this.quantity = 1,
    this.maxQuantity = 10,
  });

  double get total => price * quantity;

  Map<String, dynamic> toJson() => {
    'productId': productId, 'name': name, 'image': image,
    'price': price, 'currency': currency, 'sellerId': sellerId,
    'sellerName': sellerName, 'quantity': quantity, 'maxQuantity': maxQuantity,
  };

  factory CartEntry.fromJson(Map<String, dynamic> json) => CartEntry(
    productId: json['productId'], name: json['name'], image: json['image'] ?? '',
    price: (json['price'] as num).toDouble(), currency: json['currency'] ?? 'MWK',
    sellerId: json['sellerId'] ?? '', sellerName: json['sellerName'] ?? '',
    quantity: json['quantity'] ?? 1, maxQuantity: json['maxQuantity'] ?? 10,
  );
}

/// Cart notifier — persists to Hive per user
class CartNotifier extends StateNotifier<List<CartEntry>> {
  final Box _box;
  final String _userId;

  CartNotifier(this._box, this._userId) : super([]) {
    _load();
  }

  void _load() {
    final raw = _box.get('cart_$_userId');
    if (raw != null && raw is List) {
      state = raw.map((e) => CartEntry.fromJson(Map<String, dynamic>.from(e))).toList();
    }
  }

  void _save() {
    _box.put('cart_$_userId', state.map((e) => e.toJson()).toList());
  }

  void addProduct(Product product) {
    final idx = state.indexWhere((c) => c.productId == product.id);
    if (idx >= 0) {
      final entry = state[idx];
      if (entry.quantity < entry.maxQuantity) {
        state[idx] = CartEntry(
          productId: entry.productId, name: entry.name, image: entry.image,
          price: entry.price, currency: entry.currency,
          sellerId: entry.sellerId, sellerName: entry.sellerName,
          quantity: entry.quantity + 1, maxQuantity: entry.maxQuantity,
        );
      }
    } else {
      state = [...state, CartEntry(
        productId: product.id, name: product.name,
        image: product.imageUrls.isNotEmpty ? product.imageUrls.first : '',
        price: product.price, currency: product.currency,
        sellerId: product.sellerId, sellerName: product.sellerName,
      )];
    }
    _save();
  }

  void removeProduct(String productId) {
    state = state.where((c) => c.productId != productId).toList();
    _save();
  }

  void updateQuantity(String productId, int delta) {
    final idx = state.indexWhere((c) => c.productId == productId);
    if (idx < 0) return;
    final newQty = state[idx].quantity + delta;
    if (newQty < 1) {
      removeProduct(productId);
      return;
    }
    if (newQty > state[idx].maxQuantity) return;
    state[idx] = CartEntry(
      productId: state[idx].productId, name: state[idx].name, image: state[idx].image,
      price: state[idx].price, currency: state[idx].currency,
      sellerId: state[idx].sellerId, sellerName: state[idx].sellerName,
      quantity: newQty, maxQuantity: state[idx].maxQuantity,
    );
    _save();
  }

  void clear() {
    state = [];
    _save();
  }

  double get totalAmount => state.fold(0, (sum, e) => sum + e.total);
  int get itemCount => state.fold(0, (sum, e) => sum + e.quantity);
  bool get isEmpty => state.isEmpty;
}

final cartProvider = StateNotifierProvider.autoDispose.family<CartNotifier, List<CartEntry>, String>((ref, userId) {
  final box = Hive.box('cart');
  return CartNotifier(box, userId);
});

final cartTotalProvider = Provider.family<double, String>((ref, userId) {
  final cart = ref.watch(cartProvider(userId));
  return cart.fold(0, (sum, e) => sum + e.total);
});

final cartCountProvider = Provider.family<int, String>((ref, userId) {
  final cart = ref.watch(cartProvider(userId));
  return cart.fold(0, (sum, e) => sum + e.quantity);
});