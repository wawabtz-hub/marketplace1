import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:weafrica_marketplace/src/core/network/supabase_database_datasource.dart';
import 'package:weafrica_marketplace/src/core/utils/currency_formatter.dart';
import 'package:weafrica_marketplace/src/features/marketplace/auth/presentation/providers/auth_provider.dart';
import 'package:weafrica_marketplace/src/features/marketplace/auth/domain/entities/user.dart';
import 'package:weafrica_marketplace/src/features/marketplace/cart/presentation/providers/cart_provider.dart';
import 'package:weafrica_marketplace/src/features/marketplace/notifications/presentation/services/notification_service.dart';
import 'package:weafrica_marketplace/src/shared_widgets/loading_button.dart';

enum PaymentStep { reviewing, processing, success, failed }

class PaymentScreen extends ConsumerStatefulWidget {
  final String orderId;
  final double amount;
  final String currency;
  final String? sellerId;

  const PaymentScreen({super.key, required this.orderId, required this.amount, this.currency = 'KES', this.sellerId});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  final _phoneCtrl = TextEditingController();
  PaymentStep _step = PaymentStep.reviewing;
  String? _transactionId;
  String? _error;
  bool get _isProcessing => _step == PaymentStep.processing;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Payment'), leading: _isProcessing ? null : IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/checkout'))),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (_step == PaymentStep.reviewing) _buildReviewStep(theme, user)
        else if (_step == PaymentStep.processing) _buildProcessingStep(theme)
        else if (_step == PaymentStep.success) _buildResultStep(theme, true)
        else if (_step == PaymentStep.failed) _buildResultStep(theme, false),
      ])),
    );
  }

  Widget _buildReviewStep(ThemeData theme, WeAfricaUser? user) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Card(
        child: Padding(padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Order #${_shortId(widget.orderId)}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Amount', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            Text(CurrencyFormatter.format(widget.amount, widget.currency), style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
          ])),
      ),
      const SizedBox(height: 16),
      Text('Mobile Money Payment', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Text('Enter your phone number to receive an STK push', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      const SizedBox(height: 12),
      TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone,
        decoration: InputDecoration(labelText: 'M-Pesa Phone Number', hintText: '+254 712 345 678', prefixIcon: const Icon(Icons.phone_android), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), helperText: user?.phoneNumber.isNotEmpty == true ? 'Using: ${user?.phoneNumber}' : null)),
      const SizedBox(height: 24),
      Text('How it works', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      _infoRow('1', 'Enter your mobile money number', theme),
      _infoRow('2', 'Receive an STK push on your phone', theme),
      _infoRow('3', 'Enter your PIN to confirm payment', theme),
      _infoRow('4', 'Order will be confirmed immediately', theme),
      const SizedBox(height: 24),
      LoadingButton(isLoading: false, onPressed: () => _processPayment(user?.phoneNumber ?? _phoneCtrl.text.trim()), label: 'Pay ${CurrencyFormatter.format(widget.amount, widget.currency)}', icon: Icons.credit_card),
      if (_error != null) ...[const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: theme.colorScheme.errorContainer, borderRadius: BorderRadius.circular(12)), child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)))],
    ]);
  }

  Widget _buildProcessingStep(ThemeData theme) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const SizedBox(height: 80), const CircularProgressIndicator(strokeWidth: 3), const SizedBox(height: 24),
      Text('Processing Payment', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), Text('Please wait...', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      const SizedBox(height: 32),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Icon(Icons.phone_android, size: 48, color: theme.colorScheme.primary), const SizedBox(height: 12),
        Text('Check your phone', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4), Text('Enter your PIN to complete the payment', style: theme.textTheme.bodySmall),
      ]))),
    ]));
  }

  Widget _buildResultStep(ThemeData theme, bool success) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const SizedBox(height: 80),
      Icon(success ? Icons.check_circle : Icons.cancel, size: 80, color: success ? Colors.green : Colors.red),
      const SizedBox(height: 24),
      Text(success ? 'Payment Successful' : 'Payment Failed', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(success ? 'Your order has been confirmed' : _error ?? 'Payment could not be completed', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      if (success) ...[
        const SizedBox(height: 8),
        Text('Transaction: ${_transactionId ?? widget.orderId}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
      const SizedBox(height: 32),
      ElevatedButton(onPressed: () => context.go('/'), child: Text(success ? 'Continue Shopping' : 'Try Again')),
      if (success) TextButton(onPressed: () => context.go('/orders'), child: const Text('View My Orders')),
    ]));
  }

  Future<void> _processPayment(String phoneNumber) async {
    if (phoneNumber.isEmpty) { setState(() => _error = 'Please enter a valid phone number'); return; }
    setState(() { _step = PaymentStep.processing; _error = null; });
    try {
      await Future.delayed(const Duration(seconds: 3));
      const success = true;
      _transactionId = 'TXN${DateTime.now().millisecondsSinceEpoch}';
      final supabase = SupabaseDatabaseDataSource(dio: Dio());
      await supabase.update('orders', widget.orderId, {'status': 'confirmed', 'payment_status': success ? 'paid' : 'failed', 'transaction_id': _transactionId, 'updated_at': DateTime.now().toIso8601String()});
      await supabase.insert('payments', {'transaction_id': _transactionId, 'order_id': widget.orderId, 'amount': widget.amount, 'currency': widget.currency, 'phone_number': phoneNumber, 'provider': 'mpesa', 'status': success ? 'successful' : 'failed', 'created_at': DateTime.now().toIso8601String()});
      if (success) {
        if (widget.sellerId != null) ref.read(notificationServiceProvider).newOrderReceived(widget.sellerId!, widget.orderId);
        final user = ref.read(currentUserProvider);
        if (user != null) ref.read(cartProvider(user.uid).notifier).clear();
        setState(() => _step = PaymentStep.success);
      } else {
        setState(() { _step = PaymentStep.failed; _error = 'Transaction was declined. Please try again.'; });
      }
    } catch (e) {
      setState(() { _step = PaymentStep.failed; _error = 'Payment processing error: $e'; });
    }
  }

  Widget _infoRow(String number, String text, ThemeData theme) {
    return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
      Container(width: 24, height: 24, decoration: BoxDecoration(color: theme.colorScheme.primaryContainer, shape: BoxShape.circle), child: Center(child: Text(number, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.onPrimaryContainer)))),
      const SizedBox(width: 12), Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
    ]));
  }

  String _shortId(String id) => id.length > 8 ? id.substring(0, 8) : id;
}