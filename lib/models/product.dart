class Product {
  final String code;
  final String? name;
  final String? brands;
  final String? imageUrl;
  final String? nutriscore;
  final double? kcal100g;
  final double? proteins100g;
  final double? carbs100g;
  final double? fat100g;
  final String? ingredients;

  const Product({
    required this.code,
    this.name,
    this.brands,
    this.imageUrl,
    this.nutriscore,
    this.kcal100g,
    this.proteins100g,
    this.carbs100g,
    this.fat100g,
    this.ingredients,
  });

  /// Vrai si les trois macros sont renseignées par Open Food Facts.
  bool get hasMacros =>
      proteins100g != null && carbs100g != null && fat100g != null;

  String get formattedTitle =>
      '${name ?? 'Produit sans nom'} by ${brands ?? 'marque inconnue'}';

  /// Petite description construite à partir des infos disponibles.
  String get formattedDescription {
    final parts = <String>[];

    if (nutriscore != null) {
      parts.add(
        'Nutri-Score ${nutriscore!.toUpperCase()} : ${_nutriscoreLabel()}',
      );
    }
    if (kcal100g != null) {
      parts.add('${kcal100g!.round()} kcal / 100 g');
    }
    if (hasMacros) {
      parts.add(
        'Pour 100 g : protéines ${_g(proteins100g!)}, '
        'glucides ${_g(carbs100g!)}, lipides ${_g(fat100g!)}',
      );
    }
    if (ingredients != null && ingredients!.isNotEmpty) {
      parts.add('Ingrédients : $ingredients');
    }

    return parts.isEmpty ? 'Aucune information disponible' : parts.join('\n');
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final nutriments = json['nutriments'] as Map<String, dynamic>?;

    final grade = json['nutriscore_grade'] as String?;
    const validGrades = ['a', 'b', 'c', 'd', 'e'];

    return Product(
      code: json['code'] as String,
      name: json['product_name'] as String?,
      brands: json['brands'] as String?,
      imageUrl: json['image_front_small_url'] as String?,
      nutriscore: validGrades.contains(grade) ? grade : null,
      kcal100g: (nutriments?['energy-kcal_100g'] as num?)?.toDouble(),
      proteins100g: (nutriments?['proteins_100g'] as num?)?.toDouble(),
      carbs100g: (nutriments?['carbohydrates_100g'] as num?)?.toDouble(),
      fat100g: (nutriments?['fat_100g'] as num?)?.toDouble(),
      ingredients:
          (json['ingredients_text_fr'] as String?) ??
          (json['ingredients_text'] as String?),
    );
  }

  static String _g(double value) => '${value.toStringAsFixed(1)} g';

  String _nutriscoreLabel() {
    switch (nutriscore!.toLowerCase()) {
      case 'a':
        return 'excellent';
      case 'b':
        return 'bon';
      case 'c':
        return 'moyen';
      case 'd':
        return 'à limiter';
      case 'e':
        return 'à consommer rarement';
      default:
        return 'inconnu';
    }
  }
}
