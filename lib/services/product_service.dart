import 'dart:convert';

import 'package:food_app/models/product.dart';
import 'package:http/http.dart' as http;

class ProductService {
  static const _host = 'world.openfoodfacts.org';
  static const _headers = {'User-Agent': 'Mordu/1.0 (projet etudiant Flutter)'};
  static const _fields =
      'code,product_name,brands,image_front_small_url,nutriscore_grade,'
      'nutriments,ingredients_text_fr,ingredients_text';

  static const _codes = [
    '3017624010701', // Nutella
    '5449000000996', // Coca-Cola
    '7622210449283', // Prince
    '3068320114453', // Badoit
    '5410126842579', // Gaufre Lotus
  ];

  /// Récupère UN produit : GET /api/v3/product/{code}
  Future<Product> fetchProduct(String code) async {
    final uri = Uri.https(_host, '/api/v3/product/$code', {
      'fields': _fields,
      'lc': 'fr',
    });
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode != 200) {
      throw Exception('Erreur HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['status'] != 'success' || data['product'] == null) {
      throw Exception('Produit $code introuvable');
    }
    return Product.fromJson(data['product'] as Map<String, dynamic>);
  }

  /// Récupère tous les produits de la liste, en parallèle.
  Future<List<Product>> fetchProducts() {
    return Future.wait(_codes.map(fetchProduct));
  }

  /// Recherche des produits par nom : GET /cgi/search.pl?search_terms=...
  Future<List<Product>> searchProducts(String query) async {
    final uri = Uri.https(_host, '/cgi/search.pl', {
      'search_terms': query,
      'json': '1',
      'page_size': '20',
      'fields': _fields,
      'lc': 'fr',
    });
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode != 200) {
      throw Exception('Erreur HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final products = data['products'] as List<dynamic>? ?? [];
    return products
        .map((json) => Product.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
