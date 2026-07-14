import 'package:cloud_firestore/cloud_firestore.dart';

class RatingModel {
  final String id;
  final String userId;
  final String menuId;
  final String orderId;
  final int score;
  final String comment;
  final DateTime createdAt;

  RatingModel({
    required this.id,
    required this.userId,
    required this.menuId,
    required this.orderId,
    required this.score,
    this.comment = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory RatingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RatingModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      menuId: data['menuId'] ?? '',
      orderId: data['orderId'] ?? '',
      score: data['score'] ?? 0,
      comment: data['comment'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'menuId': menuId,
      'orderId': orderId,
      'score': score,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
