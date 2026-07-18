import 'package:flutter/material.dart';
import 'package:afri_commerce/models/seller_model.dart';
import 'package:afri_commerce/models/product_model.dart';

class SellerProvider extends ChangeNotifier {
  final List<String> _followedSellers = [];
  SellerModel? _selectedSeller;
  final bool _isLoading = false;
  final String? _error = null;

  List<String> get followedSellers => _followedSellers;
  SellerModel? get selectedSeller => _selectedSeller;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool isFollowing(String sellerId) => _followedSellers.contains(sellerId);

  void toggleFollowSeller(String sellerId) {
    if (_followedSellers.contains(sellerId)) {
      _followedSellers.remove(sellerId);
    } else {
      _followedSellers.add(sellerId);
    }
    notifyListeners();
  }

  void selectSeller(SellerModel seller) {
    _selectedSeller = seller;
    notifyListeners();
  }

  List<ProductModel> getSellerProducts(String sellerId) {
    // Mock: return products filtered by seller
    // In real app, filter from database
    final allProducts = [
      ...demoPopularProducts,
      ...demoFlashSaleProducts,
      ...demoBestSellersProducts,
      ...kidsProducts,
    ];

    // For now, return all products (they'll all be associated with "fashion_boutique")
    // In production, products would have sellerId field
    return allProducts.take(8).toList();
  }

  double getSellerAverageRating(String sellerId) {
    final seller = getSellerById(sellerId);
    return seller?.rating ?? 0.0;
  }

  String getSellerName(String sellerId) {
    final seller = getSellerById(sellerId);
    return seller?.name ?? 'Unknown Seller';
  }

  void clearSelectedSeller() {
    _selectedSeller = null;
    notifyListeners();
  }
}
