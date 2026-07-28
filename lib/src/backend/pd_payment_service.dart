import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

class PDPaymentResult {
  final bool success;
  final String? transactionRef;
  final String? responseCode;
  final String? responseMessage;
  final String? paymentStatus;

  PDPaymentResult({
    required this.success,
    this.transactionRef,
    this.responseCode,
    this.responseMessage,
    this.paymentStatus,
  });

  bool get isInitiated => paymentStatus == 'initiated';

  factory PDPaymentResult.fromMap(Map<String, dynamic> data) {
    return PDPaymentResult(
      success: data['success'] == true,
      transactionRef: data['transactionRef']?.toString(),
      responseCode: data['responseCode']?.toString(),
      responseMessage: data['responseMessage']?.toString(),
      paymentStatus: data['paymentStatus']?.toString(),
    );
  }
}

class PDVerificationResult {
  final bool success;
  final bool exists;
  final String? paymentStatus;
  final String? responseCode;
  final String? responseMessage;
  final String? transactionRef;
  final int? amount;
  final String? orderId;

  PDVerificationResult({
    required this.success,
    required this.exists,
    this.paymentStatus,
    this.responseCode,
    this.responseMessage,
    this.transactionRef,
    this.amount,
    this.orderId,
  });

  bool get isCompleted => paymentStatus == 'completed';

  factory PDVerificationResult.fromMap(Map<String, dynamic> data) {
    return PDVerificationResult(
      success: data['success'] == true,
      exists: data['exists'] == true,
      paymentStatus: data['paymentStatus']?.toString(),
      responseCode: data['responseCode']?.toString(),
      responseMessage: data['responseMessage']?.toString(),
      transactionRef: data['transactionRef']?.toString(),
      amount: data['amount'] is int ? data['amount'] : int.tryParse(data['amount']?.toString() ?? ''),
      orderId: data['orderId']?.toString(),
    );
  }
}

class PDPaymentService {
  PDPaymentService._();

  static final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(
    region: 'asia-south1',
  );

  static Future<PDPaymentResult> initiateJazzCashPayment({
    required int amount,
    required String customerPhone,
    String customerName = '',
    required String orderId,
    String billReference = '',
    String description = '',
  }) async {
    try {
      final result = await _functions
          .httpsCallable('initiateJazzCashPayment')
          .call({
        'amount': amount,
        'customerPhone': customerPhone,
        'customerName': customerName,
        'orderId': orderId,
        'billReference': billReference,
        'description': description,
      });

      final data = result.data as Map<String, dynamic>;
      final paymentResult = PDPaymentResult.fromMap(data);

      debugPrint('JazzCash payment initiated: $paymentResult');
      return paymentResult;
    } catch (error) {
      debugPrint('initiateJazzCashPayment error: $error');
      rethrow;
    }
  }

  static Future<PDVerificationResult> verifyPayment({
    String? transactionRef,
    String? orderId,
  }) async {
    try {
      final result = await _functions
          .httpsCallable('verifyJazzCashPayment')
          .call({
        'transactionRef': transactionRef,
        'orderId': orderId,
      });

      final data = result.data as Map<String, dynamic>;
      return PDVerificationResult.fromMap(data);
    } catch (error) {
      debugPrint('verifyJazzCashPayment error: $error');
      rethrow;
    }
  }

  static String errorMessage(dynamic error) {
    if (error is FirebaseFunctionsException) {
      switch (error.code) {
        case 'functions/failed-precondition':
          return 'JazzCash is not configured. Contact admin.';
        case 'functions/invalid-argument':
          return error.message ?? 'Invalid payment request.';
        case 'functions/unauthenticated':
          return 'Authentication error. Try logging in again.';
        case 'functions/internal':
          return 'Payment service error. Check if Firebase Functions emulator is running.';
        default:
          return error.message ?? 'Payment service error.';
      }
    }

    if (error is Exception) {
      final String text = error.toString();
      if (text.contains('failed-precondition')) {
        return 'JazzCash is not configured. Contact admin.';
      }
    }

    return 'Something went wrong during payment processing.';
  }
}
