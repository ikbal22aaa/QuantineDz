import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cantine_universitaire/features/wallet/data/models/wallet_model.dart';
import 'package:cantine_universitaire/shared/services/firebase_service.dart';
import 'package:cantine_universitaire/core/utils/qr_generator.dart';

class WalletRepository {
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  Future<WalletModel?> getWallet(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists) {
      return WalletModel.fromFirestore(doc);
    }
    return null;
  }

  Stream<WalletModel?> getWalletStream(String userId) {
    return _firestore.collection('users').doc(userId).snapshots().map((doc) {
      if (doc.exists) {
        return WalletModel.fromFirestore(doc);
      }
      return null;
    });
  }

  Future<void> topUp({
    required String userId,
    required double amount,
    required String method,
  }) async {
    final transactionId = QrGenerator.generateTransactionId();

    // Add to wallet
    await _firestore.collection('users').doc(userId).update({
      'walletBalance': FieldValue.increment(amount),
      'lastUpdated': FieldValue.serverTimestamp(),
    });

    // Record transaction
    await _firestore.collection('transactions').doc(transactionId).set({
      'userId': userId,
      'orderId': 'WALLET_TOPUP',
      'amount': amount,
      'method': method,
      'status': 'success',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deduct({
    required String userId,
    required double amount,
  }) async {
    await _firestore.collection('users').doc(userId).update({
      'walletBalance': FieldValue.increment(-amount),
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }
}
