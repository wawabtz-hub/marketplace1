import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weafrica_marketplace/src/core/network/supabase_database_datasource.dart';
import 'package:weafrica_marketplace/src/core/utils/currency_formatter.dart';
import 'package:weafrica_marketplace/src/features/marketplace/auth/presentation/providers/auth_provider.dart';
import 'package:weafrica_marketplace/src/features/marketplace/cart/presentation/providers/cart_provider.dart';
import 'package:weafrica_marketplace/src/shared_widgets/loading_button.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _paymentMethod = 'mobile_money';
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final userId = user?.uid ?? '';
    final cart = ref.watch(cartProvider(userId));
    final cartNotifier = ref.read(cartProvider(userId).notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(leading: BackButton(), title: const Text('Checkout')),
      body: cart.isEmpty
          ? Center(child: Text('Your cart is empty', style: theme.textTheme.titleMedium))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                // Order summary
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Order Summary', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      ...cart.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(children: [
                          Expanded(child: Text('${item.name} x${item.quantity}', style: theme.textTheme.bodyMedium)),
                          Text(CurrencyFormatter.format(item.total, item.currency), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        ]),
                      )),
                      const Divider(),
                      Row(children: [
                        const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const Spacer(),
                        Text(CurrencyFormatter.format(cartNotifier.totalAmount, 'MWK'),
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.colorScheme.primary)),
                      ]),
                    ]),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _addressCtrl, maxLines: 2,
                  decoration: InputDecoration(labelText: 'Delivery Address *', hintText: 'Street, area, landmark...', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneCtrl, keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: 'Contact Phone *', hintText: '+265 88 123 4567', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesCtrl, maxLines: 2,
                  decoration: InputDecoration(labelText: 'Delivery Notes (optional)', hintText: 'Gate number, floor...', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                ),
                const SizedBox(height: 16),
                Text('Payment Method', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'mobile_money', label: Text('Airtel Money / TNM Mpamba'), icon: Icon(Icons.phone_android)),
                    ButtonSegment(value: 'cash', label: Text('Cash on Delivery'), icon: Icon(Icons.money)),
                  ],
                  selected: {_paymentMethod},
                  onSelectionChanged: (v) => setState(() => _paymentMethod = v.first),
                ),
                const SizedBox(height: 24),
                if (_error != null)
                  Container(padding: const EdgeInsets.all(12), margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(color: theme.colorScheme.errorContainer, borderRadius: BorderRadius.circular(12)),
                    child: Text(_error!, style: TextStyle(color: theme.colorScheme.error))),
                LoadingButton(
                  isLoading: _isSubmitting,
                  onPressed: () => _placeOrder(userId, cart, cartNotifier),
                  label: 'Place Order',
                  icon: Icons.check_circle,
                ),
              ]),
            ),
    );
  }

  Future<void> _placeOrder(String userId, List<CartEntry> cart, CartNotifier cartNotifier) async {
    if (_addressCtrl.text.isEmpty || _phoneCtrl.text.isEmpty) {
      setState(() => _error = 'Please fill in delivery address and phone number');
      return;
    }

    setState(() { _isSubmitting = true; _error = null; });

    try {
      final items = cart.map((e) => {
        'productId': e.productId, 'name': e.name, 'image': e.image,
        'price': e.price, 'quantity': e.quantity, 'currency': e.currency,
      }).toList();

      final supabase = SupabaseDatabaseDataSource(dio: Dio());
      await supabase.insert('orders', {
        'buyer_id': userId,
        'buyer_name': ref.read(currentUserProvider)?.displayName ?? 'Buyer',
        'buyer_phone': _phoneCtrl.text.trim(),
        'seller_id': cart.first.sellerId,
        'seller_name': cart.first.sellerName,
        'items': items,
        'total_amount': cart.fold(0.0, (s, e) => s + e.total),
        'currency': 'MWK',
        'status': 'pending',
        'payment_status': 'unpaid',
        'shipping_address': _addressCtrl.text.trim(),
        'delivery_notes': _notesCtrl.text.trim(),
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      cartNotifier.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed!'), backgroundColor: Colors.green));
        context.go('/');
      }
    } catch (e) {
      setState(() { _isSubmitting = false; _error = 'Failed to place order: $e'; });
    }
  }
}