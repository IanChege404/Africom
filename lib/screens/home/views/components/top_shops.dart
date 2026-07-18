import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/seller_model.dart';
import 'package:afri_commerce/components/shop_card.dart';
import 'package:afri_commerce/providers/seller_provider.dart';

class TopShops extends StatelessWidget {
  const TopShops({super.key});

  @override
  Widget build(BuildContext context) {
    // Get top sellers by rating
    final topSellers = demoSellers
        .where((seller) => seller.rating >= 4.5 && seller.isVerified)
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    if (topSellers.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: defaultPadding,
            vertical: defaultPadding / 2,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Top Shops',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    'Verified sellers with great ratings',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
          child: Row(
            children: List.generate(
              topSellers.length,
              (index) => Consumer<SellerProvider>(
                builder: (context, sellerProvider, _) {
                  final seller = topSellers[index];
                  return ShopCard(
                    seller: seller,
                    onFollowPressed: () {
                      sellerProvider.toggleFollowSeller(seller.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            sellerProvider.isFollowing(seller.id)
                                ? 'Following ${seller.name}'
                                : 'Unfollowed ${seller.name}',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: defaultPadding),
      ],
    );
  }
}
