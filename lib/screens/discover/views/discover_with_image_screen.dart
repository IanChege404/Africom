import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/components/product/product_card.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/product_model.dart';
import 'package:afri_commerce/providers/product_provider.dart';

/// Mock visual-search screen: since there is no real image-recognition
/// backend yet, "scanning" an image simply surfaces the current popular
/// products as similar-looking matches.
class DiscoverWithImageScreen extends StatefulWidget {
  const DiscoverWithImageScreen({super.key});

  @override
  State<DiscoverWithImageScreen> createState() =>
      _DiscoverWithImageScreenState();
}

class _DiscoverWithImageScreenState extends State<DiscoverWithImageScreen> {
  bool _isScanning = false;
  bool _hasResults = false;

  Future<void> _pickImage() async {
    setState(() {
      _isScanning = true;
      _hasResults = false;
    });
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _isScanning = false;
      _hasResults = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        final results = demoPopularProducts.take(6).toList();
        return Scaffold(
          appBar: AppBar(
            title: const Text('Discover with Image'),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DottedBorderBox(isScanning: _isScanning, onTap: _pickImage),
                const SizedBox(height: defaultPadding),
                Text(
                  'Snap or upload a photo to find similar items in our catalog.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: defaultPadding),
                if (_hasResults) ...[
                  Text(
                    'Similar items',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: defaultPadding,
                        crossAxisSpacing: defaultPadding,
                        childAspectRatio: 0.66,
                      ),
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final product = results[index];
                        final productId = productProvider.getProductId(product);
                        return ProductCard(
                          image: product.image,
                          title: product.title,
                          brandName: product.brandName,
                          price: product.price,
                          priceAfetDiscount: product.priceAfetDiscount,
                          dicountpercent: product.dicountpercent,
                          press: () =>
                              context.push('/product-details/$productId'),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class DottedBorderBox extends StatelessWidget {
  const DottedBorderBox({
    super.key,
    required this.isScanning,
    required this.onTap,
  });

  final bool isScanning;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Upload or take a photo to search',
      child: InkWell(
        onTap: isScanning ? null : onTap,
        borderRadius: BorderRadius.circular(defaultBorderRadious),
        child: Container(
          height: 180,
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.primary,
              style: BorderStyle.solid,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(defaultBorderRadious),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          child: Center(
            child: isScanning
                ? const CircularProgressIndicator()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 40,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      const Text('Tap to upload a photo'),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
