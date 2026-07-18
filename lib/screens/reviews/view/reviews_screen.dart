import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/review_model.dart';
import 'package:afri_commerce/providers/product_provider.dart';
import 'package:afri_commerce/screens/reviews/data/reviews_data.dart';

class ReviewsScreen extends StatefulWidget {
  final String productId;

  const ReviewsScreen({
    super.key,
    required this.productId,
  });

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  int _selectedRating = 0;

  List<ReviewModel> get filteredReviews {
    final allReviews = getReviewsForProduct(widget.productId);
    if (_selectedRating == 0) {
      return allReviews;
    }
    return allReviews.where((r) => r.rating == _selectedRating).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        final product = productProvider.getProductById(widget.productId);
        if (product == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Product Reviews')),
            body: Center(child: const Text('Product not found')),
          );
        }

        final reviews = getReviewsForProduct(widget.productId);
        final averageRating = reviews.isEmpty
            ? 0.0
            : reviews.map((r) => r.rating).reduce((a, b) => a + b) /
                reviews.length;
        final totalReviews = reviews.length;

        return Scaffold(
          appBar: AppBar(
            title: const Text("Customer Reviews"),
            centerTitle: true,
            actions: [
              TextButton(
                onPressed: () =>
                    context.push('/add-reviews/${widget.productId}'),
                child: const Text('Write a review'),
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${averageRating.toStringAsFixed(1)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .displaySmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).primaryColor,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              RatingBar.builder(
                                initialRating: averageRating,
                                minRating: 0,
                                direction: Axis.horizontal,
                                allowHalfRating: true,
                                itemCount: 5,
                                itemSize: 20,
                                itemBuilder: (context, _) => const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                ),
                                onRatingUpdate: (_) {},
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$totalReviews Reviews',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(5, (i) {
                              final rating = 5 - i;
                              final count = reviews
                                  .where((r) => r.rating == rating)
                                  .length;
                              return Row(
                                children: [
                                  Text('$rating ★'),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 100,
                                    height: 8,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: totalReviews == 0
                                            ? 0
                                            : count / totalReviews,
                                        minHeight: 8,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text('$count',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                ],
                              );
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: defaultPadding * 1.5),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilterChip(
                            label: const Text('All'),
                            selected: _selectedRating == 0,
                            onSelected: (_) {
                              setState(() => _selectedRating = 0);
                            },
                          ),
                          ...List.generate(5, (i) {
                            final rating = 5 - i;
                            return FilterChip(
                              label: Text('$rating ★'),
                              selected: _selectedRating == rating,
                              onSelected: (_) {
                                setState(() => _selectedRating = rating);
                              },
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverList.builder(
                itemCount: filteredReviews.length,
                itemBuilder: (context, index) {
                  final review = filteredReviews[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding,
                      vertical: defaultPadding / 2,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              backgroundImage: NetworkImage(review.avatar),
                              radius: 24,
                            ),
                            const SizedBox(width: defaultPadding),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              review.reviewer,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall,
                                            ),
                                            if (review.verified)
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.verified,
                                                    size: 12,
                                                    color: Colors.green,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    'Verified Purchase',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall,
                                                  ),
                                                ],
                                              ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        review.date,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  RatingBar.builder(
                                    initialRating: review.rating.toDouble(),
                                    minRating: 0,
                                    direction: Axis.horizontal,
                                    allowHalfRating: false,
                                    itemCount: 5,
                                    itemSize: 16,
                                    itemBuilder: (context, _) => const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                    ),
                                    onRatingUpdate: (_) {},
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    review.title,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(review.review,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(Icons.thumb_up_outlined,
                                          size: 16,
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.color),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Helpful (${review.helpful})',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: defaultPadding),
                        const Divider(),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
