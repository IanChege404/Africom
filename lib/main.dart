import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:afri_commerce/app.dart';
import 'package:afri_commerce/database/database_service.dart';
import 'package:afri_commerce/database/seed_data.dart';
import 'package:afri_commerce/providers/user_profile_adapter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(UserProfileAdapter());
  await DatabaseService.init();

  // Seed database on first run
  if (DatabaseService.getProductsBox().isEmpty) {
    await SeedData.seed();
  }

  runApp(const AfriCommerceApp());
}
