import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cantine_universitaire/features/pre_order/data/models/order_model.dart';
import 'package:cantine_universitaire/shared/services/firebase_service.dart';
import 'package:cantine_universitaire/core/utils/qr_generator.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  Future<OrderModel> createOrder({
    required String userId,
    required String canteenId,
    required String menuId,
    required String menuName,
    required double totalAmount,
    required String paymentMethod,
    DateTime? scheduledPickupTime,
    String? transactionId,
  }) async {
    final orderId = QrGenerator.generateOrderId();
    final qrData = QrGenerator.generateQrData(
      orderId: orderId,
      userId: userId,
      menuName: menuName,
      pickupTime: scheduledPickupTime != null
          ? '${scheduledPickupTime.hour}:${scheduledPickupTime.minute}'
          : 'ASAP',
    );

    final order = OrderModel(
      id: orderId,
      userId: userId,
      canteenId: canteenId,
      menuId: menuId,
      menuName: menuName,
      status: paymentMethod == 'wallet' ? 'paid' : 'pending',
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      qrCode: qrData,
      scheduledPickupTime: scheduledPickupTime,
      transactionId: transactionId,
    );

    await _firestore.collection('orders').doc(orderId).set(order.toMap());

    return order;
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _firestore.collection('orders').doc(orderId).update({
      'status': status,
    });
  }

  Future<List<OrderModel>> getUserOrders(String userId) async {
    final snapshot = await _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => OrderModel.fromFirestore(doc))
        .toList();
  }

  Stream<List<OrderModel>> getUserOrdersStream(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList());
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    final doc = await _firestore.collection('orders').doc(orderId).get();
    if (doc.exists) {
      return OrderModel.fromFirestore(doc);
    }
    return null;
  }

  Future<void> cancelOrder(String orderId) async {
    await _firestore.collection('orders').doc(orderId).update({
      'status': 'cancelled',
    });
  }
}
