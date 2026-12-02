import 'package:food_app/models/product.dart';
import 'package:food_app/screens/scanner_screen.dart';
import 'package:food_app/services/product_service.dart';
import 'package:material_ui/material_ui.dart';

/// Champ de code-barres + boutons « Rechercher » et « Scanner ».
/// Quand un produit est trouvé, il est transmis à [onProductFound] :
/// c'est l'écran parent qui décide quoi en faire.
class BarcodeInput extends StatefulWidget {
  const BarcodeInput({super.key, required this.onProductFound});

  final void Function(Product product) onProductFound;

  @override
  State<BarcodeInput> createState() => _BarcodeInputState();
}

class _BarcodeInputState extends State<BarcodeInput> {
  final _codeController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final product = await ProductService().fetchProduct(code);
      if (!mounted) return;
      widget.onProductFound(product);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Aucun produit trouvé pour le code $code');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _scan() async {
    // Ouvre le scanner et attend le code qu'il renvoie (null si on revient)
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const ScannerScreen()),
    );
    if (code == null) return;

    _codeController.text = code;
    _search();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _codeController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Entrez un code-barre',
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _isLoading ? null : _search,
          icon: const Icon(Icons.search),
          label: const Text('Rechercher'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _isLoading ? null : _scan,
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Scanner'),
        ),
        if (_isLoading) ...[
          const SizedBox(height: 16),
          const Center(child: CircularProgressIndicator()),
        ],
        if (_error != null) ...[
          const SizedBox(height: 16),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }
}
