import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/review_model.dart';
import 'package:afri_commerce/screens/reviews/data/reviews_data.dart';

class AddReviewScreen extends StatefulWidget {
  const AddReviewScreen({super.key, required this.productId});

  final String productId;

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _reviewController = TextEditingController();
  double _rating = 5;

  @override
  void dispose() {
    _titleController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final newReview = ReviewModel(
      id: 'review_${DateTime.now().millisecondsSinceEpoch}',
      productId: widget.productId,
      reviewer: 'You',
      avatar: 'https://i.imgur.com/RYm3Zow.png',
      rating: _rating.round(),
      date: 'Just now',
      title: _titleController.text.trim(),
      review: _reviewController.text.trim(),
      helpful: 0,
      verified: true,
    );
    addReviewForProduct(newReview);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thanks for your review!')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Write a Review'), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                Text(
                  'Your rating',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Center(
                  child: RatingBar.builder(
                    initialRating: _rating,
                    minRating: 1,
                    itemCount: 5,
                    itemSize: 36,
                    itemBuilder: (context, _) =>
                        const Icon(Icons.star, color: Colors.amber),
                    onRatingUpdate: (value) => setState(() => _rating = value),
                  ),
                ),
                const SizedBox(height: defaultPadding),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please add a title'
                      : null,
                ),
                const SizedBox(height: defaultPadding),
                TextFormField(
                  controller: _reviewController,
                  decoration: const InputDecoration(
                    labelText: 'Your review',
                    alignLabelWithHint: true,
                  ),
                  maxLines: 5,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please share a few words about the product'
                      : null,
                ),
                const SizedBox(height: defaultPadding * 1.5),
                ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Submit Review'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
