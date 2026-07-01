import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String id;
  final int recipeId;
  final String userName;
  final String comment;
  final double rating;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.recipeId,
    required this.userName,
    required this.comment,
    required this.rating,
    required this.createdAt,
  });


  factory Review.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Review(
      id: doc.id,
      recipeId: data['recipeId'] ?? 0,
      userName: data['userName'] ?? 'Anonymous',
      comment: data['comment'] ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }


  
  Map<String, dynamic> toFirestore() {
    return {
      'recipeId': recipeId,
      'userName': userName,
      'comment': comment,
      'rating': rating,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}