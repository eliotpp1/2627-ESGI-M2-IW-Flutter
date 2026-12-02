import 'package:food_app/providers/liked_provider.dart';
import 'package:food_app/widgets/product_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Affiche les produits likés, lus depuis le Provider.
class LikedProductsScreen extends StatelessWidget {
  const LikedProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch : l'écran se met à jour dès qu'un produit est liké ou retiré
    final likedModel = context.watch<LikedModel>();
    final products = likedModel.items;

    return Scaffold(
      appBar: AppBar(title: Text('Mes likes (${likedModel.count})')),
      body: products.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Aucun produit liké pour le moment.\n'
                  'Ouvre un produit et appuie sur 👍',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];

                return Dismissible(
                  key: ValueKey(product.code),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) =>
                      context.read<LikedModel>().remove(product),
                  child: ProductCard(product: product),
                );
              },
            ),
    );
  }
}
