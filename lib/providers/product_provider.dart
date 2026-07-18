import 'package:flutter/material.dart';
import 'package:afri_commerce/models/product_model.dart';
import 'package:afri_commerce/services/api_service.dart';
import 'package:afri_commerce/database/database_service.dart';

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

  // Database-backed products
  List<ProductModel> _dbProducts = [];
  bool _isLoading = false;
  String? _error;

  List<String> get favorites => _favorites;
  List<String> get wishlisted => _wishlisted;
  List<String> get recentSearches => _recentSearches;
  List<ProductModel> get filteredProducts => _filteredProducts;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;
  List<String> get selectedCategories => _selectedCategories;
  List<int> get selectedRatings => _selectedRatings;
  List<ProductModel> get dbProducts => _dbProducts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool isFavorite(String productId) => _favorites.contains(productId);
  bool isWishlisted(String productId) => _wishlisted.contains(productId);

  ProductProvider() {
    _loadFromDatabase();
  }

  void _loadFromDatabase() {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final dbMaps = DatabaseService.getAllProducts();
      _dbProducts = dbMaps.map((m) => ProductModel.fromJson(m)).toList();
    } catch (e) {
      _dbProducts = [];
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<ProductModel> getProductsByCategory(String category) {
    if (_dbProducts.isNotEmpty) {
      return _dbProducts.where((p) => p.category == category).toList();
    }
    return demoPopularProducts;
  }

  List<ProductModel> getFlashSaleProducts() {
    if (_dbProducts.isNotEmpty) {
      return _dbProducts.where((p) => p.id.startsWith('flash_')).toList();
    }
    return demoFlashSaleProducts;
  }

  List<ProductModel> getPopularProducts() {
    if (_dbProducts.isNotEmpty) {
      return _dbProducts.where((p) => p.id.startsWith('prod_')).toList();
    }
    return demoPopularProducts;
  }

  List<ProductModel> getBestSellers() {
    if (_dbProducts.isNotEmpty) {
      return _dbProducts.where((p) => p.id.startsWith('best_')).toList();
    }
    return demoBestSellersProducts;
  }

  List<ProductModel> getKidsProducts() {
    if (_dbProducts.isNotEmpty) {
      return _dbProducts.where((p) => p.id.startsWith('kids_')).toList();
    }
    return kidsProducts;
  }

  Future<void> refreshFromDatabase() async {
    _loadFromDatabase();
  }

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
    final source = _dbProducts.isNotEmpty ? _dbProducts : demoPopularProducts;
    if (_searchQuery.isEmpty) return source;

    return source.where((product) {
      return product.title.toLowerCase().contains(_searchQuery) ||
          product.brandName.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  List<ProductModel> getAllProducts() {
    if (_dbProducts.isNotEmpty) {
      final ids = <String>{};
      final unique = <ProductModel>[];
      for (final p in _dbProducts) {
        if (ids.add(p.id)) unique.add(p);
      }
      return unique;
    }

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

  ProductModel? getProductById(String productId) {
    // Try database first
    if (_dbProducts.isNotEmpty) {
      for (final product in _dbProducts) {
        if (product.id == productId) return product;
      }
    }
    // Fallback to demo lists
    for (final product in getAllProducts()) {
      if (getProductId(product) == productId) {
        return product;
      }
    }
    return null;
  }

  // Fetch products from API
  Future<void> fetchProductsFromAPI() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get('/products');
      if (response is List) {
        final items = response as List<dynamic>;
        final products = items.map((p) {
          final pMap = p as Map<String, dynamic>;
          return ProductModel(
            id: pMap['id'] as String? ?? 'unknown',
            title: pMap['title'] as String? ?? '',
            price: ((pMap['price'] ?? 0) as num).toDouble(),
            priceAfetDiscount: pMap['priceAfetDiscount'] != null
                ? (pMap['priceAfetDiscount'] as num).toDouble()
                : null,
            dicountpercent: pMap['dicountpercent'] as int?,
            brandName: pMap['brandName'] as String? ?? '',
            image: pMap['image'] as String? ?? '',
          );
        }).toList();

        // Save to database
        await DatabaseService.saveProducts(
          products.map((p) => p.toJson()).toList(),
        );

        _dbProducts = products;
        _filteredProducts = products;
      }
    } catch (e) {
      _error = e.toString();
      if (_dbProducts.isEmpty) {
        _filteredProducts = demoPopularProducts;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
