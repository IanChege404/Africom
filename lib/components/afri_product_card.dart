import 'package:flutter/material.dart';
import 'package:afri_commerce/components/afri_shimmer.dart';
import 'package:afri_commerce/models/product_model.dart';

enum AfriProductCardVariant { grid, list, skeleton }

class AfriProductCard extends StatelessWidget {
  const AfriProductCard({
    super.key,
    required this.variant,
    this.product,
    this.onTap,
  });

  final AfriProductCardVariant variant;
  final ProductModel? product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (variant == AfriProductCardVariant.skeleton) {
      return const AfriShimmer(
        child: Card(
          child: SizedBox(height: 110, width: double.infinity),
        ),
      );
    }

    final data = product;
    if (data == null) return const SizedBox.shrink();

    final content = variant == AfriProductCardVariant.grid
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _image(data.image)),
              const SizedBox(height: 8),
              Text(data.title, maxLines: 2, overflow: TextOverflow.ellipsis),
              Text('${data.price}',
                  style: Theme.of(context).textTheme.titleMedium),
            ],
          )
        : Row(
            children: [
              SizedBox(width: 100, height: 100, child: _image(data.image)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(data.title,
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Text('${data.price}',
                        style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              )
            ],
          );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: SizedBox(
            height: variant == AfriProductCardVariant.grid ? 220 : 110,
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _image(String url) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: Colors.grey.shade200,
          child: const Icon(Icons.image_not_supported),
        ),
      ),
    );
  }
}
