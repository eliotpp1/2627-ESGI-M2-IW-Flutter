import 'dart:convert';

import 'package:food_app/models/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sauvegarde l'historique de like sur l'appareil.
class ProductStorage {
  static const _key = 'liked_products';

  Future<List<Product>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_key);
      if (text == null) return [];

      final list = jsonDecode(text) as List<dynamic>;
      return list
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> save(List<Product> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(entries.map((entry) => entry.toJson()).toList());
    await prefs.setString(_key, text);
  }
}
