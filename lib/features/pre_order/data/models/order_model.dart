import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String userId;
  final String canteenId;
  final String menuId;
  final String menuName;
  final String status;
  final double totalAmount;
  final String paymentMethod;
  final String? qrCode;
  final DateTime? scheduledPickupTime;
  final DateTime createdAt;
  final String? transactionId;

  OrderModel({
    required this.id,
    required this.userId,
    required this.canteenId,
    required this.menuId,
    required this.menuName,
    required this.status,
    required this.totalAmount,
    required this.paymentMethod,
    this.qrCode,
    this.scheduledPickupTime,
    DateTime? createdAt,
    this.transactionId,
  }) : createdAt = createdAt ?? DateTime.now();

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      canteenId: data['canteenId'] ?? '',
      menuId: data['menuId'] ?? '',
      menuName: data['menuName'] ?? '',
      status: data['status'] ?? 'pending',
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      paymentMethod: data['paymentMethod'] ?? 'wallet',
      qrCode: data['qrCode'],
      scheduledPickupTime: (data['scheduledPickupTime'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      transactionId: data['transactionId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'canteenId': canteenId,
      'menuId': menuId,
      'menuName': menuName,
      'status': status,
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'qrCode': qrCode,
      'scheduledPickupTime': scheduledPickupTime != null
          ? Timestamp.fromDate(scheduledPickupTime!)
          : null,
      'createdAt': FieldValue.serverTimestamp(),
      'transactionId': transactionId,
    };
  }

  OrderModel copyWith({
    String? id,
    String? userId,
    String? canteenId,
    String? menuId,
    String? menuName,
    String? status,
    double? totalAmount,
    String? paymentMethod,
    String? qrCode,
    DateTime? scheduledPickupTime,
    DateTime? createdAt,
    String? transactionId,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      canteenId: canteenId ?? this.canteenId,
      menuId: menuId ?? this.menuId,
      menuName: menuName ?? this.menuName,
      status: status ?? this.status,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      qrCode: qrCode ?? this.qrCode,
      scheduledPickupTime: scheduledPickupTime ?? this.scheduledPickupTime,
      createdAt: createdAt ?? this.createdAt,
      transactionId: transactionId ?? this.transactionId,
    );
  }
}
