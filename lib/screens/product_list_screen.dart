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
  final _service = ProductService();
  late Future<List<Product>> _future;
  int? _productCount;

  @override
  void initState() {
    super.initState();
    _load('');
  }

  void _load(String query) {
    final trimmed = query.trim();
    final future = trimmed.isEmpty
        ? _service.fetchProducts()
        : _service.searchProducts(trimmed);

    setState(() {
      _future = future;
      _productCount = null;
    });

    future.then((products) {
      if (mounted && _future == future) {
        setState(() => _productCount = products.length);
      }
    }, onError: (_) {});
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher un produit par nom',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: _load,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _future,
              builder: _buildBody,
            ),
          ),
        ],
      ),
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
    if (products.isEmpty) {
      return const Center(child: Text('Aucun produit trouvé'));
    }
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(product: product);
      },
    );
  }
}
