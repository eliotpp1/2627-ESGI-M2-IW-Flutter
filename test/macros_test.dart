import 'package:flutter_test/flutter_test.dart';
import 'package:food_app/models/consumption_entry.dart';
import 'package:food_app/models/product.dart';

void main() {
  test('lit les macros pour 100 g dans la réponse Open Food Facts', () {
    final product = Product.fromJson({
      'code': '123',
      'nutriments': {
        'energy-kcal_100g': 539,
        'proteins_100g': 6.3,
        'carbohydrates_100g': 57.5,
        'fat_100g': 30.9,
      },
    });

    expect(product.hasMacros, isTrue);
    expect(product.proteins100g, 6.3);
    expect(product.carbs100g, 57.5);
    expect(product.fat100g, 30.9);
  });

  test('calcule les macros d’une quantité et les additionne', () {
    const product = Product(
      code: '123',
      kcal100g: 100,
      proteins100g: 10,
      carbs100g: 20,
      fat100g: 5,
    );

    final entry = ConsumptionEntry.fromProduct(product, 50);
    expect(entry.macros.proteins, 5);
    expect(entry.macros.carbs, 10);
    expect(entry.macros.fat, 2.5);

    final total = Macros.sum([entry, entry]);
    expect(total.proteins, 10);
    expect(total.shortText, 'P 10 g · G 20 g · L 5 g');
  });

  test('une macro absente compte pour 0', () {
    const product = Product(code: '123', proteins100g: 10);
    final macros = Macros.fromProduct(product, 200);
    expect(macros.proteins, 20);
    expect(macros.carbs, 0);
    expect(product.hasMacros, isFalse);
  });
}
