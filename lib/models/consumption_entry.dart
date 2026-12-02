import 'package:food_app/models/product.dart';

class ConsumptionEntry {
  const ConsumptionEntry({
    required this.product,
    required this.grams,
    required this.calories,
    required this.date,
  });

  final Product product;
  final double grams;
  final double calories;
  final DateTime date;

  factory ConsumptionEntry.fromProduct(Product product, double grams) {
    return ConsumptionEntry(
      product: product,
      grams: grams,
      calories: (product.kcal100g ?? 0) * grams / 100,
      date: DateTime.now(),
    );
  }

  String get dayKey => date.toIso8601String().substring(0, 10);

  Map<String, dynamic> toJson() => {
    'code': product.code,
    'name': product.name,
    'grams': grams,
    'calories': calories,
    'date': date.toIso8601String(),
  };

  /// Pour relire une entrée sauvegardée.
  factory ConsumptionEntry.fromJson(Map<String, dynamic> json) {
    return ConsumptionEntry(
      product: Product(
        code: json['code'] as String,
        name: json['name'] as String?,
      ),
      grams: (json['grams'] as num).toDouble(),
      calories: (json['calories'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
    );
  }
}
