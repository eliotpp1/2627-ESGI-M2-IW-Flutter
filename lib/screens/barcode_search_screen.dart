import 'package:food_app/screens/detail_screen.dart';
import 'package:food_app/widgets/barcode_input.dart';
import 'package:material_ui/material_ui.dart';

class BarcodeSearchScreen extends StatelessWidget {
  const BarcodeSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recherche par code-barres')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: BarcodeInput(
            onProductFound: (product) => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductDetailScreen(product: product),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
