import 'package:flutter/material.dart';
import '../models/review.dart';
import '../services/review_s.dart';

class ReviewsSection extends StatefulWidget {
  final int recipeId;

  const ReviewsSection({super.key, required this.recipeId});

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  final ReviewService _reviewService = ReviewService();


  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();


  double _selectedRating = 5;


  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_nameController.text.trim().isEmpty || _commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in your name and comment')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final newReview = Review(
      id: '',
      recipeId: widget.recipeId,
      userName: _nameController.text.trim(),
      comment: _commentController.text.trim(),
      rating: _selectedRating,
      createdAt: DateTime.now(),
    );

    await _reviewService.addReview(newReview);


    _nameController.clear();
    _commentController.clear();
    setState(() {
      _selectedRating = 5;
      _isSubmitting = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review posted!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reviews',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        _buildReviewForm(),
        const SizedBox(height: 20),

        _buildReviewsList(),
      ],
    );
  }

  Widget _buildReviewForm() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Leave a review', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),


          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: 'Your name',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),


          TextField(
            controller: _commentController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'what do you think?',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),


          Row(
            children: [
              const Text('Rating: '),
              ...List.generate(5, (index) {
                final starValue = index + 1;
                return GestureDetector(
                  onTap: () => setState(() => _selectedRating = starValue.toDouble()),
                  child: Icon(
                    starValue <= _selectedRating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 26,
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 10),


          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitReview,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: _isSubmitting
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
                  : const Text('Submit Review', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  // live list using streambuilder
  Widget _buildReviewsList() {

    return StreamBuilder<List<Review>>(
      stream: _reviewService.watchReviewsForRecipe(widget.recipeId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Text('Could not load reviews: ${snapshot.error}');
        }

        final reviews = snapshot.data ?? [];

        if (reviews.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No reviews!',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        // stack
        return Column(
          children: reviews.map((review) => _buildReviewCard(review)).toList(),
        );
      },
    );
  }

  Widget _buildReviewCard(Review review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(review.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              ...List.generate(5, (i) {
                return Icon(
                  i < review.rating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 14,
                );
              }),
            ],
          ),
          const SizedBox(height: 6),
          Text(review.comment, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}