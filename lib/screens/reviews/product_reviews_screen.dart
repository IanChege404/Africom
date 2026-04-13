import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:afri_commerce/constants.dart';

class ProductReviewsScreen extends StatefulWidget {
  final String productTitle;
  final double averageRating;
  final int totalReviews;

  const ProductReviewsScreen({
    super.key,
    required this.productTitle,
    required this.averageRating,
    required this.totalReviews,
  });

  @override
  State<ProductReviewsScreen> createState() => _ProductReviewsScreenState();
}

class _ProductReviewsScreenState extends State<ProductReviewsScreen> {
  int _selectedRating = 0; // 0 = all, 1-5 = specific rating

  final List<Map<String, dynamic>> _mockReviews = [
    {
      'reviewer': 'Sarah M.',
      'avatar': 'https://i.imgur.com/RYm3Zow.png',
      'rating': 5,
      'date': '2 days ago',
      'title': 'Amazing quality!',
      'review':
          'Exactly what I was looking for. The product arrived quickly and is even better than in the photos. Highly recommend!',
      'helpful': 24,
      'verified': true,
    },
    {
      'reviewer': 'John D.',
      'avatar': 'https://i.imgur.com/kEn8Zw0.png',
      'rating': 4,
      'date': '1 week ago',
      'title': 'Good, but slightly oversized',
      'review':
          'Good quality product. However, it runs a bit large. Size down if you prefer a snug fit.',
      'helpful': 15,
      'verified': true,
    },
    {
      'reviewer': 'Emma L.',
      'avatar': 'https://i.imgur.com/l0E4GyF.png',
      'rating': 5,
      'date': '2 weeks ago',
      'title': 'Perfect!',
      'review': 'Love it! Great value for money. Will definitely buy again.',
      'helpful': 31,
      'verified': true,
    },
    {
      'reviewer': 'Michael T.',
      'avatar': 'https://i.imgur.com/K9fGvL1.png',
      'rating': 3,
      'date': '3 weeks ago',
      'title': 'Average',
      'review':
          'It\'s okay. Not bad, but not amazing either. Works as described.',
      'helpful': 8,
      'verified': false,
    },
    {
      'reviewer': 'Jessica R.',
      'avatar': 'https://i.imgur.com/O2pZ5k6.png',
      'rating': 5,
      'date': '1 month ago',
      'title': 'Exceeded expectations',
      'review':
          'Super happy with this purchase. The customer service was also very helpful.',
      'helpful': 42,
      'verified': true,
    },
  ];

  List<Map<String, dynamic>> get filteredReviews {
    if (_selectedRating == 0) {
      return _mockReviews;
    }
    return _mockReviews.where((r) => r['rating'] == _selectedRating).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Customer Reviews"),
        centerTitle: true,
      ),
      body: CustomScrollView(
        slivers: [
          // Summary Section
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Average Rating
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.averageRating}',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ),
                          ),
                          RatingBar.builder(
                            initialRating: widget.averageRating,
                            minRating: 0,
                            direction: Axis.horizontal,
                            allowHalfRating: true,
                            itemCount: 5,
                            itemSize: 16,
                            itemBuilder: (context, _) => Icon(
                              Icons.star,
                              color: Theme.of(context).primaryColor,
                            ),
                            onRatingUpdate: (rating) {},
                            ignoreGestures: true,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${widget.totalReviews} reviews',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(width: defaultPadding * 2),
                      // Rating distribution
                      Expanded(
                        child: Column(
                          children: [
                            for (int i = 5; i >= 1; i--)
                              Padding(
                                padding: const EdgeInsets.only(
                                    bottom: defaultPadding / 2),
                                child: Row(
                                  children: [
                                    Text(
                                      '$i★',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: (i == 5
                                              ? 0.8
                                              : i == 4
                                                  ? 0.6
                                                  : i == 3
                                                      ? 0.3
                                                      : 0.1),
                                          minHeight: 4,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      width: 30,
                                      child: Text(
                                        i == 5
                                            ? '${(80 * widget.totalReviews ~/ 100)}%'
                                            : i == 4
                                                ? '${(60 * widget.totalReviews ~/ 100)}%'
                                                : '${(30 * widget.totalReviews ~/ 100)}%',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: defaultPadding * 1.5),
                  Divider(
                    color: Theme.of(context).dividerColor,
                  ),
                ],
              ),
            ),
          ),

          // Rating Filter
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: defaultPadding,
                vertical: defaultPadding / 2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter by rating',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Wrap(
                    spacing: defaultPadding / 2,
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: _selectedRating == 0,
                        onSelected: (selected) {
                          setState(() {
                            _selectedRating = 0;
                          });
                        },
                      ),
                      for (int i = 5; i >= 1; i--)
                        FilterChip(
                          label: Text('$i★'),
                          selected: _selectedRating == i,
                          onSelected: (selected) {
                            setState(() {
                              _selectedRating = selected ? i : 0;
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Reviews List
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final review = filteredReviews[index];
                return _buildReviewCard(context, review);
              },
              childCount: filteredReviews.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(BuildContext context, Map<String, dynamic> review) {
    return Container(
      padding: const EdgeInsets.all(defaultPadding),
      margin: const EdgeInsets.only(bottom: defaultPadding / 2),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Reviewer info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(review['avatar']),
              ),
              const SizedBox(width: defaultPadding),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          review['reviewer'],
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        if (review['verified'])
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: defaultPadding / 2,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Verified',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.green,
                                    fontSize: 10,
                                  ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    RatingBar.builder(
                      initialRating: review['rating'].toDouble(),
                      minRating: 0,
                      direction: Axis.horizontal,
                      allowHalfRating: true,
                      itemCount: 5,
                      itemSize: 14,
                      itemBuilder: (context, _) => Icon(
                        Icons.star,
                        color: Theme.of(context).primaryColor,
                      ),
                      onRatingUpdate: (rating) {},
                      ignoreGestures: true,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      review['date'],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: defaultPadding),

          // Review title
          Text(
            review['title'],
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),

          // Review text
          Text(
            review['review'],
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: defaultPadding),

          // Helpful button
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.thumb_up_outlined),
                iconSize: 18,
                onPressed: () {},
              ),
              Text(
                '${review['helpful']} helpful',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
