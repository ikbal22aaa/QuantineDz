import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cantine_universitaire/features/rating/data/models/rating_model.dart';
import 'package:cantine_universitaire/shared/services/firebase_service.dart';

class RatingRepository {
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  Future<void> submitRating({
    required String userId,
    required String menuId,
    required String orderId,
    required int score,
    String comment = '',
  }) async {
    final rating = RatingModel(
      id: '',
      userId: userId,
      menuId: menuId,
      orderId: orderId,
      score: score,
      comment: comment,
    );

    await _firestore.collection('ratings').add(rating.toMap());

    // Update menu average rating
    await _updateMenuRating(menuId);
  }

  Future<void> _updateMenuRating(String menuId) async {
    final ratingsSnapshot = await _firestore
        .collection('ratings')
        .where('menuId', isEqualTo: menuId)
        .get();

    double totalScore = 0;
    for (final doc in ratingsSnapshot.docs) {
      totalScore += (doc.data()['score'] ?? 0).toDouble();
    }

    final averageRating = ratingsSnapshot.docs.isNotEmpty
        ? totalScore / ratingsSnapshot.docs.length
        : 0.0;

    await _firestore.collection('menus').doc(menuId).update({
      'rating': double.parse(averageRating.toStringAsFixed(1)),
      'totalRatings': ratingsSnapshot.docs.length,
    });
  }

  Future<List<RatingModel>> getMenuRatings(String menuId) async {
    final snapshot = await _firestore
        .collection('ratings')
        .where('menuId', isEqualTo: menuId)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .get();

    return snapshot.docs
        .map((doc) => RatingModel.fromFirestore(doc))
        .toList();
  }

  Future<RatingModel?> getUserRatingForMenu(
      String userId, String menuId) async {
    final snapshot = await _firestore
        .collection('ratings')
        .where('userId', isEqualTo: userId)
        .where('menuId', isEqualTo: menuId)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return RatingModel.fromFirestore(snapshot.docs.first);
    }
    return null;
  }
}
