import 'package:food_app/models/product.dart';
import 'package:food_app/screens/detail_screen.dart';
import 'package:material_ui/material_ui.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onTap});

  final Product product;

  /// Action au clic. Par défaut, ouvre l'écran détail du produit.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.imageUrl;

    return Card(
      child: ListTile(
        leading: SizedBox(
          width: 56,
          height: 56,
          child: imageUrl == null
              ? const Icon(Icons.fastfood)
              : Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image),
                ),
        ),
        title: Text(
          product.formattedTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        onTap:
            onTap ??
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailScreen(product: product),
                ),
              );
            },
      ),
    );
  }
}
