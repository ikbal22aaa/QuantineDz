import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cantine_universitaire/features/payment/data/models/transaction_model.dart';
import 'package:cantine_universitaire/features/payment/data/repositories/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository();
});

final walletBalanceProvider = FutureProvider.family<double, String>((ref, userId) async {
  return ref.watch(paymentRepositoryProvider).getUserWalletBalance(userId);
});

final userTransactionsProvider =
    FutureProvider.family<List<TransactionModel>, String>((ref, userId) async {
  return ref.watch(paymentRepositoryProvider).getUserTransactions(userId);
});

final paymentProvider = StateNotifierProvider<PaymentNotifier, PaymentState>((ref) {
  return PaymentNotifier(ref.read(paymentRepositoryProvider));
});

class PaymentState {
  final bool isProcessing;
  final bool isTopUp;
  final String? error;
  final String? successMessage;
  final TransactionModel? currentTransaction;
  final String? generatedRipNumber;

  PaymentState({
    this.isProcessing = false,
    this.isTopUp = false,
    this.error,
    this.successMessage,
    this.currentTransaction,
    this.generatedRipNumber,
  });

  PaymentState copyWith({
    bool? isProcessing,
    bool? isTopUp,
    String? error,
    String? successMessage,
    TransactionModel? currentTransaction,
    String? generatedRipNumber,
  }) {
    return PaymentState(
      isProcessing: isProcessing ?? this.isProcessing,
      isTopUp: isTopUp ?? this.isTopUp,
      error: error,
      successMessage: successMessage,
      currentTransaction: currentTransaction ?? this.currentTransaction,
      generatedRipNumber: generatedRipNumber ?? this.generatedRipNumber,
    );
  }
}

class PaymentNotifier extends StateNotifier<PaymentState> {
  final PaymentRepository _paymentRepository;

  PaymentNotifier(this._paymentRepository) : super(PaymentState());

  Future<void> processMockPayment({
    required String userId,
    required String orderId,
    required double amount,
    required String method,
  }) async {
    state = state.copyWith(isProcessing: true, error: null);
    try {
      final transaction = await _paymentRepository.processMockPayment(
        userId: userId,
        orderId: orderId,
        amount: amount,
        method: method,
      );
      state = state.copyWith(
        isProcessing: false,
        currentTransaction: transaction,
        generatedRipNumber: transaction.mockRipNumber,
        successMessage: 'Payment successful!',
      );
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Payment failed. Please try again.',
      );
    }
  }

  Future<void> processWalletPayment({
    required String userId,
    required String orderId,
    required double amount,
  }) async {
    state = state.copyWith(isProcessing: true, error: null);
    try {
      await _paymentRepository.processWalletPayment(
        userId: userId,
        orderId: orderId,
        amount: amount,
      );
      state = state.copyWith(
        isProcessing: false,
        successMessage: 'Payment successful!',
      );
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Payment failed. Please try again.',
      );
    }
  }

  Future<void> topUpWallet({
    required String userId,
    required double amount,
    required String method,
  }) async {
    state = state.copyWith(isTopUp: true, error: null);
    try {
      await _paymentRepository.topUpWallet(
        userId: userId,
        amount: amount,
        method: method,
      );
      state = state.copyWith(
        isTopUp: false,
        successMessage: 'Wallet topped up successfully!',
      );
    } catch (e) {
      state = state.copyWith(
        isTopUp: false,
        error: 'Top-up failed. Please try again.',
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}
