/// Payment providers supported
enum PaymentProvider {
  paychangu,
  flutterwave,
  mpesaDirect,
  mtnDirect,
  paystack;

  String get displayName => switch (this) {
        PaymentProvider.paychangu => 'PayChangu',
        PaymentProvider.flutterwave => 'Flutterwave',
        PaymentProvider.mpesaDirect => 'M-Pesa',
        PaymentProvider.mtnDirect => 'MTN Mobile Money',
        PaymentProvider.paystack => 'Paystack',
      };
}

/// Payment status enum
enum PaymentStatus { pending, processing, success, failed, refunded }

/// Payment request to initiate a mobile money payment
class PaymentRequest {
  final String orderId;
  final double amount;
  final String currency;
  final String phoneNumber;
  final PaymentProvider provider;
  final String description;
  final String? customerName;
  final String? customerEmail;

  const PaymentRequest({
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.phoneNumber,
    this.provider = PaymentProvider.paychangu,
    required this.description,
    this.customerName,
    this.customerEmail,
  });
}

/// Payment result from a payment attempt
class PaymentResult {
  final bool success;
  final String transactionId;
  final PaymentStatus status;
  final String? message;
  final Map<String, dynamic>? rawResponse;

  const PaymentResult({
    required this.success,
    required this.transactionId,
    required this.status,
    this.message,
    this.rawResponse,
  });
}