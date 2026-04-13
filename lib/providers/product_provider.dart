import 'package:flutter/material.dart';
import 'package:afri_commerce/models/product_model.dart';

class ProductProvider extends ChangeNotifier {
  final List<String> _favorites = [];
  final List<String> _wishlisted = [];
  final List<String> _recentSearches = [];

  // Filter state
  List<ProductModel> _filteredProducts = [];
  double _minPrice = 0;
  double _maxPrice = 2000;
  final List<String> _selectedCategories = [];
  final List<int> _selectedRatings = [];
  String _searchQuery = '';

  List<String> get favorites => _favorites;
  List<String> get wishlisted => _wishlisted;
  List<String> get recentSearches => _recentSearches;
  List<ProductModel> get filteredProducts => _filteredProducts;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;
  List<String> get selectedCategories => _selectedCategories;
  List<int> get selectedRatings => _selectedRatings;

  bool isFavorite(String productId) => _favorites.contains(productId);
  bool isWishlisted(String productId) => _wishlisted.contains(productId);

  void toggleFavorite(String productId) {
    if (_favorites.contains(productId)) {
      _favorites.remove(productId);
    } else {
      _favorites.add(productId);
    }
    notifyListeners();
  }

  void toggleWishlist(String productId) {
    if (_wishlisted.contains(productId)) {
      _wishlisted.remove(productId);
    } else {
      _wishlisted.add(productId);
    }
    notifyListeners();
  }

  void addToFavorites(String productId) {
    if (!_favorites.contains(productId)) {
      _favorites.add(productId);
      notifyListeners();
    }
  }

  void removeFromFavorites(String productId) {
    if (_favorites.contains(productId)) {
      _favorites.remove(productId);
      notifyListeners();
    }
  }

  void addToWishlist(String productId) {
    if (!_wishlisted.contains(productId)) {
      _wishlisted.add(productId);
      notifyListeners();
    }
  }

  void removeFromWishlist(String productId) {
    if (_wishlisted.contains(productId)) {
      _wishlisted.remove(productId);
      notifyListeners();
    }
  }

  void clearFavorites() {
    _favorites.clear();
    notifyListeners();
  }

  void clearWishlist() {
    _wishlisted.clear();
    notifyListeners();
  }

  // Search functionality
  void search(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();

    // Add to recent searches
    if (query.isNotEmpty && !_recentSearches.contains(query)) {
      _recentSearches.insert(0, query);
      if (_recentSearches.length > 10) {
        _recentSearches.removeAt(_recentSearches.length - 1);
      }
    }
    notifyListeners();
  }

  void clearRecentSearches() {
    _recentSearches.clear();
    notifyListeners();
  }

  // Filter functionality
  void setPriceRange(double min, double max) {
    _minPrice = min;
    _maxPrice = max;
    _applyFilters();
    notifyListeners();
  }

  void toggleCategory(String category) {
    if (_selectedCategories.contains(category)) {
      _selectedCategories.remove(category);
    } else {
      _selectedCategories.add(category);
    }
    _applyFilters();
    notifyListeners();
  }

  void toggleRating(int rating) {
    if (_selectedRatings.contains(rating)) {
      _selectedRatings.remove(rating);
    } else {
      _selectedRatings.add(rating);
    }
    _applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _minPrice = 0;
    _maxPrice = 2000;
    _selectedCategories.clear();
    _selectedRatings.clear();
    _searchQuery = '';
    _filteredProducts = [];
    notifyListeners();
  }

  void applyFilters({
    required double min,
    required double max,
    required List<String> categories,
    required List<int> ratings,
  }) {
    _minPrice = min;
    _maxPrice = max;

    _selectedCategories
      ..clear()
      ..addAll(categories);

    _selectedRatings
      ..clear()
      ..addAll(ratings);

    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredProducts = _getProductsByQuery().where((product) {
      final price = product.priceAfetDiscount ?? product.price;
      final inPriceRange = price >= _minPrice && price <= _maxPrice;

      final category = _categoryForProduct(product);
      final matchesCategory =
          _selectedCategories.isEmpty || _selectedCategories.contains(category);

      final productRating = _ratingForProduct(product);
      final minSelectedRating = _selectedRatings.isEmpty
          ? 1
          : _selectedRatings.reduce((a, b) => a < b ? a : b);
      final matchesRating =
          _selectedRatings.isEmpty || productRating >= minSelectedRating;

      return inPriceRange && matchesCategory && matchesRating;
    }).toList();
  }

  String getProductId(ProductModel product) {
    final imageSeed = product.image.length;
    final titleSeed = product.title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final brandSeed = product.brandName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final priceSeed = (product.price * 100).round();
    return '${brandSeed}_${titleSeed}_${priceSeed}_$imageSeed';
  }

  ProductModel? getProductById(String productId) {
    for (final product in getAllProducts()) {
      if (getProductId(product) == productId) {
        return product;
      }
    }
    return null;
  }

  String _categoryForProduct(ProductModel product) {
    final title = product.title.toLowerCase();
    if (title.contains('kid') || title.contains('child')) return 'kids';
    if (title.contains('women') ||
        title.contains('woman') ||
        title.contains('dress') ||
        title.contains('ruffle')) {
      return 'womans';
    }
    if (title.contains('men') || title.contains('man')) return 'mans';
    return 'accessories';
  }

  int _ratingForProduct(ProductModel product) {
    final hasDiscount =
        product.dicountpercent != null && product.dicountpercent! > 0;
    if (hasDiscount && product.dicountpercent! >= 30) return 5;
    if (hasDiscount && product.dicountpercent! >= 20) return 4;
    if (hasDiscount && product.dicountpercent! >= 10) return 3;
    return 2;
  }

  List<ProductModel> _getProductsByQuery() {
    if (_searchQuery.isEmpty) {
      return demoPopularProducts;
    }

    return demoPopularProducts.where((product) {
      return product.title.toLowerCase().contains(_searchQuery) ||
          product.brandName.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  // Get all products
  List<ProductModel> getAllProducts() {
    final allProducts = [
      ...demoPopularProducts,
      ...demoFlashSaleProducts,
      ...demoBestSellersProducts,
      ...kidsProducts,
    ];

    final ids = <String>{};
    final uniqueProducts = <ProductModel>[];
    for (final product in allProducts) {
      final id = getProductId(product);
      if (ids.add(id)) {
        uniqueProducts.add(product);
      }
    }

    return uniqueProducts;
  }

  // Get products by category (mock implementation)
  List<ProductModel> getProductsByCategory(String category) {
    return demoPopularProducts;
  }

  // Get flash sale products
  List<ProductModel> getFlashSaleProducts() {
    return demoFlashSaleProducts;
  }
}
