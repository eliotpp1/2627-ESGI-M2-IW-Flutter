import 'package:food_app/models/product.dart';
import 'package:food_app/services/product_service.dart';
import 'package:food_app/widgets/product_card.dart';
import 'package:material_ui/material_ui.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late Future<List<Product>> _future;
  int? _productCount;

  @override
  void initState() {
    super.initState();
    _future = ProductService().fetchProducts();

    // Quand les produits sont arrivés, on met à jour le nombre dans le titre
    _future.then(
      (products) {
        if (mounted) {
          setState(() => _productCount = products.length);
        }
      },
      // En cas d'erreur, c'est le FutureBuilder qui l'affiche : rien à faire ici
      onError: (_) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _productCount == null
              ? 'Magasin'
              : 'Magasin ($_productCount produits)',
        ),
      ),
      body: FutureBuilder<List<Product>>(future: _future, builder: _buildBody),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AsyncSnapshot<List<Product>> snapshot,
  ) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return const Center(child: Text('Erreur de chargement'));
    }

    final products = snapshot.data!;
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(product: product);
      },
    );
  }
}
