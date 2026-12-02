import 'package:food_app/models/product.dart';
import 'package:food_app/providers/liked_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // Le dislike reste local à l'écran (setState),
  // le like est partagé dans toute l'appli (Provider).
  bool _disliked = false;

  void _toggleLike(bool isLiked) {
    final likedModel = context.read<LikedModel>();
    if (isLiked) {
      likedModel.remove(widget.product);
    } else {
      likedModel.add(widget.product);
      setState(() => _disliked = false); // on ne peut pas liker ET disliker
    }
  }

  void _toggleDislike(bool isLiked) {
    setState(() => _disliked = !_disliked);
    if (_disliked && isLiked) {
      context.read<LikedModel>().remove(widget.product);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final imageUrl = product.imageUrl;

    final isLiked = context.watch<LikedModel>().isLiked(product);

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 250,
            child: Center(
              child: imageUrl == null
                  ? const Icon(Icons.fastfood, size: 96)
                  : Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 96),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            product.formattedTitle,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text('Code-barres : ${product.code}', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(product.formattedDescription, textAlign: TextAlign.center),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(
                  isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                  color: isLiked ? Colors.green : null,
                ),
                onPressed: () => _toggleLike(isLiked),
              ),
              IconButton(
                icon: Icon(
                  _disliked ? Icons.thumb_down : Icons.thumb_down_outlined,
                  color: _disliked ? Colors.red : null,
                ),
                onPressed: () => _toggleDislike(isLiked),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
