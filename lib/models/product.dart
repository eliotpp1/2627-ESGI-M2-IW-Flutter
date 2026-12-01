class Product {
  final String code;
  final String? name;
  final String? brands;
  final String? imageUrl;
  final String? nutriscore;
  final double? kcal100g;
  final String? ingredients;

  Product({
    required this.code,
    this.name,
    this.brands,
    this.imageUrl,
    this.nutriscore,
    this.kcal100g,
    this.ingredients,
  });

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
    if (ingredients != null && ingredients!.isNotEmpty) {
      parts.add('Ingrédients : $ingredients');
    }

    return parts.isEmpty ? 'Aucune information disponible' : parts.join('\n');
  }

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
