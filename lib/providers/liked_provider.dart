import 'package:food_app/models/product.dart';
import 'package:food_app/services/liked_storage.dart';
import 'package:material_ui/material_ui.dart';

class LikedModel extends ChangeNotifier {
  LikedModel() {
    _load();
  }

  final _storage = LikedStorage();

  Future<void> _load() async {
    final products = await _storage.load();
    for (final product in products) {
      _items[product.code] = product;
    }
    notifyListeners();
  }

  final Map<String, Product> _items = {};

  List<Product> get items => _items.values.toList();

  int get count => _items.length;

  bool isLiked(Product product) => _items.containsKey(product.code);

  void add(Product product) {
    if (isLiked(product)) return;
    _items[product.code] = product;
    _storage.insert(product);
    notifyListeners();
  }

  void remove(Product product) {
    if (_items.remove(product.code) != null) {
      _storage.delete(product);
      notifyListeners();
    }
  }
}
