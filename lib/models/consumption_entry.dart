import 'package:food_app/models/product.dart';

/// Protéines, glucides et lipides, en grammes.
class Macros {
  const Macros({this.proteins = 0, this.carbs = 0, this.fat = 0});

  final double proteins;
  final double carbs;
  final double fat;

  Macros operator +(Macros other) => Macros(
    proteins: proteins + other.proteins,
    carbs: carbs + other.carbs,
    fat: fat + other.fat,
  );

  /// Additionne les macros d'une liste d'entrées.
  static Macros sum(Iterable<ConsumptionEntry> entries) =>
      entries.fold(const Macros(), (total, entry) => total + entry.macros);

  /// Macros d'une quantité de produit, à partir des valeurs pour 100 g.
  /// Une valeur absente compte pour 0.
  factory Macros.fromProduct(Product product, double grams) => Macros(
    proteins: (product.proteins100g ?? 0) * grams / 100,
    carbs: (product.carbs100g ?? 0) * grams / 100,
    fat: (product.fat100g ?? 0) * grams / 100,
  );

  /// Exemple : « P 12 g · G 45 g · L 8 g »
  String get shortText =>
      'P ${proteins.round()} g · G ${carbs.round()} g · L ${fat.round()} g';
}

class ConsumptionEntry {
  const ConsumptionEntry({
    this.id,
    required this.product,
    required this.grams,
    required this.calories,
    this.macros = const Macros(),
    required this.date,
  });

  /// Identifiant dans la base ; `null` tant que l'entrée n'est pas enregistrée.
  final int? id;
  final Product product;
  final double grams;
  final double calories;
  final Macros macros;
  final DateTime date;

  factory ConsumptionEntry.fromProduct(Product product, double grams) {
    return ConsumptionEntry(
      product: product,
      grams: grams,
      calories: (product.kcal100g ?? 0) * grams / 100,
      macros: Macros.fromProduct(product, grams),
      date: DateTime.now(),
    );
  }

  String get dayKey => date.toIso8601String().substring(0, 10);

  ConsumptionEntry withId(int id) => ConsumptionEntry(
    id: id,
    product: product,
    grams: grams,
    calories: calories,
    macros: macros,
    date: date,
  );

  /// Ligne de la table `consumption_entries` (sans `id`, donné par la base).
  Map<String, Object?> toRow() => {
    'code': product.code,
    'name': product.name,
    'grams': grams,
    'calories': calories,
    'proteins': macros.proteins,
    'carbs': macros.carbs,
    'fat': macros.fat,
    'date': date.toIso8601String(),
  };

  /// Pour relire une ligne de la table `consumption_entries`.
  factory ConsumptionEntry.fromRow(Map<String, Object?> row) {
    return ConsumptionEntry(
      id: row['id'] as int,
      product: Product(
        code: row['code'] as String,
        name: row['name'] as String?,
      ),
      grams: (row['grams'] as num).toDouble(),
      calories: (row['calories'] as num).toDouble(),
      macros: Macros(
        proteins: (row['proteins'] as num?)?.toDouble() ?? 0,
        carbs: (row['carbs'] as num?)?.toDouble() ?? 0,
        fat: (row['fat'] as num?)?.toDouble() ?? 0,
      ),
      date: DateTime.parse(row['date'] as String),
    );
  }
}
