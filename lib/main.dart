import 'package:food_app/models/product.dart';
import 'package:food_app/widgets/product_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final nutella = Product(
      code: '3017624010701',
      name: 'Nutella',
      brands: 'Ferrero',
      imageUrl: 'https://images.openfoodfacts.org/images/products/301/762/401/0701/front_de.98.200.jpg',
      nutriscore: 'e',
      kcal100g: 539,
    );

    return MaterialApp(
      title: 'Projet Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text('Food App')),
        body: ProductCard(product: nutella),
      ),
    );
  }
}
