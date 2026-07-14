import 'package:cloud_firestore/cloud_firestore.dart';

class MenuModel {
  final String id;
  final String canteenId;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final String category;
  final List<String> dietaryTags;
  final List<String> allergens;
  final bool isAvailable;
  final double rating;
  final int totalRatings;
  final DateTime availableDate;
  final DateTime createdAt;

  MenuModel({
    required this.id,
    required this.canteenId,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
    required this.category,
    this.dietaryTags = const [],
    this.allergens = const [],
    this.isAvailable = true,
    this.rating = 0.0,
    this.totalRatings = 0,
    DateTime? availableDate,
    DateTime? createdAt,
  })  : availableDate = availableDate ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  factory MenuModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MenuModel(
      id: doc.id,
      canteenId: data['canteenId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'],
      category: data['category'] ?? 'lunch',
      dietaryTags: List<String>.from(data['dietaryTags'] ?? []),
      allergens: List<String>.from(data['allergens'] ?? []),
      isAvailable: data['isAvailable'] ?? true,
      rating: (data['rating'] ?? 0).toDouble(),
      totalRatings: data['totalRatings'] ?? 0,
      availableDate: (data['availableDate'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'canteenId': canteenId,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'dietaryTags': dietaryTags,
      'allergens': allergens,
      'isAvailable': isAvailable,
      'rating': rating,
      'totalRatings': totalRatings,
      'availableDate': Timestamp.fromDate(availableDate),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  MenuModel copyWith({
    String? id,
    String? canteenId,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    String? category,
    List<String>? dietaryTags,
    List<String>? allergens,
    bool? isAvailable,
    double? rating,
    int? totalRatings,
    DateTime? availableDate,
  }) {
    return MenuModel(
      id: id ?? this.id,
      canteenId: canteenId ?? this.canteenId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      dietaryTags: dietaryTags ?? this.dietaryTags,
      allergens: allergens ?? this.allergens,
      isAvailable: isAvailable ?? this.isAvailable,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      availableDate: availableDate ?? this.availableDate,
    );
  }
}
