import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cantine_universitaire/features/menu/data/models/menu_model.dart';
import 'package:cantine_universitaire/features/rating/data/models/rating_model.dart';
import 'package:cantine_universitaire/shared/services/firebase_service.dart';

class MenuRepository {
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  Future<List<MenuModel>> getMenus({
    String? canteenId,
    String? category,
    DateTime? date,
  }) async {
    Query query = _firestore.collection('menus').where('isAvailable', isEqualTo: true);

    if (canteenId != null) {
      query = query.where('canteenId', isEqualTo: canteenId);
    }
    if (category != null && category != 'all') {
      query = query.where('category', isEqualTo: category);
    }
    if (date != null) {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      query = query
          .where('availableDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('availableDate', isLessThan: Timestamp.fromDate(endOfDay));
    }

    final snapshot = await query.orderBy('createdAt', descending: true).get();

    return snapshot.docs
        .map((doc) => MenuModel.fromFirestore(doc))
        .toList();
  }

  Future<MenuModel?> getMenuById(String menuId) async {
    final doc = await _firestore.collection('menus').doc(menuId).get();
    if (doc.exists) {
      return MenuModel.fromFirestore(doc);
    }
    return null;
  }

  Stream<List<MenuModel>> getMenusStream({String? canteenId, String? category}) {
    Query query = _firestore.collection('menus').where('isAvailable', isEqualTo: true);

    if (canteenId != null) {
      query = query.where('canteenId', isEqualTo: canteenId);
    }
    if (category != null && category != 'all') {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => MenuModel.fromFirestore(doc)).toList());
  }

  Future<void> rateMenu({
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
    final ratingsSnapshot = await _firestore
        .collection('ratings')
        .where('menuId', isEqualTo: menuId)
        .get();

    double totalScore = 0;
    for (final doc in ratingsSnapshot.docs) {
      totalScore += (doc.data()['score'] ?? 0).toDouble();
    }

    final averageRating = totalScore / ratingsSnapshot.docs.length;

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
}
