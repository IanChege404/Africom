import 'package:hive_flutter/hive_flutter.dart';

class DatabaseService {
  static const String productsBox = 'products';
  static const String sellersBox = 'sellers';
  static const String feedBox = 'feed';
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.openBox(productsBox);
    await Hive.openBox(sellersBox);
    await Hive.openBox(feedBox);
    await Hive.openBox(settingsBox);
  }

  static Box getProductsBox() => Hive.box(productsBox);
  static Box getSellersBox() => Hive.box(sellersBox);
  static Box getFeedBox() => Hive.box(feedBox);
  static Box getSettingsBox() => Hive.box(settingsBox);

  static Future<void> saveProducts(List<Map<String, dynamic>> products) async {
    final box = getProductsBox();
    for (final product in products) {
      await box.put(product['id'], product);
    }
  }

  static Future<void> saveProduct(Map<String, dynamic> product) async {
    final box = getProductsBox();
    await box.put(product['id'], product);
  }

  static List<Map<String, dynamic>> getAllProducts() {
    final box = getProductsBox();
    return box.values.cast<Map<String, dynamic>>().toList();
  }

  static Map<String, dynamic>? getProduct(String id) {
    final box = getProductsBox();
    return box.get(id) as Map<String, dynamic>?;
  }

  static Future<void> saveSellers(List<Map<String, dynamic>> sellers) async {
    final box = getSellersBox();
    for (final seller in sellers) {
      await box.put(seller['id'], seller);
    }
  }

  static List<Map<String, dynamic>> getAllSellers() {
    final box = getSellersBox();
    return box.values.cast<Map<String, dynamic>>().toList();
  }

  static Map<String, dynamic>? getSeller(String id) {
    final box = getSellersBox();
    return box.get(id) as Map<String, dynamic>?;
  }

  static Future<void> saveFeedItems(List<Map<String, dynamic>> items) async {
    final box = getFeedBox();
    for (final item in items) {
      await box.put(item['id'], item);
    }
  }

  static List<Map<String, dynamic>> getAllFeedItems() {
    final box = getFeedBox();
    return box.values.cast<Map<String, dynamic>>().toList();
  }

  static Future<void> saveSetting(String key, dynamic value) async {
    final box = getSettingsBox();
    await box.put(key, value);
  }

  static dynamic getSetting(String key, {dynamic defaultValue}) {
    final box = getSettingsBox();
    return box.get(key, defaultValue: defaultValue);
  }

  static Future<void> clearAll() async {
    await Hive.box(productsBox).clear();
    await Hive.box(sellersBox).clear();
    await Hive.box(feedBox).clear();
  }
}
