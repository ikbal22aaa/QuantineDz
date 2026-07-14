import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cantine_universitaire/features/payment/data/models/transaction_model.dart';
import 'package:cantine_universitaire/shared/services/firebase_service.dart';
import 'package:cantine_universitaire/core/utils/qr_generator.dart';

class PaymentRepository {
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  Future<TransactionModel> processMockPayment({
    required String userId,
    required String orderId,
    required double amount,
    required String method,
  }) async {
    final transactionId = QrGenerator.generateTransactionId();
    final mockRipNumber = method == 'baridimob'
        ? QrGenerator.generateRipNumber()
        : QrGenerator.generateCcpNumber();

    final transaction = TransactionModel(
      id: transactionId,
      userId: userId,
      orderId: orderId,
      amount: amount,
      method: method,
      status: 'pending',
      mockRipNumber: mockRipNumber,
    );

    await _firestore
        .collection('transactions')
        .doc(transactionId)
        .set(transaction.toMap());

    // Simulate payment processing delay
    await Future.delayed(const Duration(seconds: 2));

    // Mark as success
    await _firestore.collection('transactions').doc(transactionId).update({
      'status': 'success',
      'completedAt': FieldValue.serverTimestamp(),
    });

    return transaction.copyWith(
      status: 'success',
      completedAt: DateTime.now(),
    );
  }

  Future<void> processWalletPayment({
    required String userId,
    required String orderId,
    required double amount,
  }) async {
    final transactionId = QrGenerator.generateTransactionId();

    final transaction = TransactionModel(
      id: transactionId,
      userId: userId,
      orderId: orderId,
      amount: amount,
      method: 'wallet',
      status: 'success',
    );

    // Deduct from wallet
    await _firestore.collection('users').doc(userId).update({
      'walletBalance': FieldValue.increment(-amount),
    });

    // Save transaction
    await _firestore
        .collection('transactions')
        .doc(transactionId)
        .set(transaction.toMap());
  }

  Future<List<TransactionModel>> getUserTransactions(String userId) async {
    final snapshot = await _firestore
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => TransactionModel.fromFirestore(doc))
        .toList();
  }

  Future<double> getUserWalletBalance(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists) {
      return (doc.data()?['walletBalance'] ?? 0).toDouble();
    }
    return 0;
  }

  Future<void> topUpWallet({
    required String userId,
    required double amount,
    required String method,
  }) async {
    final transactionId = QrGenerator.generateTransactionId();
    final mockRipNumber = method == 'baridimob'
        ? QrGenerator.generateRipNumber()
        : QrGenerator.generateCcpNumber();

    // Add to wallet
    await _firestore.collection('users').doc(userId).update({
      'walletBalance': FieldValue.increment(amount),
    });

    // Save top-up transaction
    final transaction = TransactionModel(
      id: transactionId,
      userId: userId,
      orderId: 'WALLET_TOPUP',
      amount: amount,
      method: method,
      status: 'success',
      mockRipNumber: mockRipNumber,
    );

    await _firestore
        .collection('transactions')
        .doc(transactionId)
        .set(transaction.toMap());
  }
}
