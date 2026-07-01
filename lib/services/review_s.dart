import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review.dart';

class ReviewService {

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addReview(Review review) async {

    await _db.collection('reviews').add(review.toFirestore());
  }
  Stream<List<Review>> watchReviewsForRecipe(int recipeId) {
    return _db
        .collection('reviews')
        .where('recipeId', isEqualTo: recipeId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((querySnapshot) {

      return querySnapshot.docs
          .map((doc) => Review.fromFirestore(doc))
          .toList();
    });
  }
}