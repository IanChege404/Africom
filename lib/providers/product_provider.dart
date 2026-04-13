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

  void _applyFilters() {
    _filteredProducts = _getProductsByQuery().where((product) {
      final price = product.priceAfetDiscount ?? product.price;
      return price >= _minPrice && price <= _maxPrice;
    }).toList();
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
    return demoPopularProducts;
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
