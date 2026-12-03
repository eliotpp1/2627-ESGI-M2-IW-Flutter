import 'package:food_app/models/consumption_entry.dart';
import 'package:food_app/models/product.dart';
import 'package:food_app/providers/liked_provider.dart';
import 'package:food_app/screens/history_screen.dart';
import 'package:food_app/services/consumption_storage.dart';
import 'package:food_app/widgets/barcode_input.dart';
import 'package:food_app/widgets/macros_row.dart';
import 'package:food_app/widgets/product_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class DailyConsumeScreen extends StatefulWidget {
  const DailyConsumeScreen({super.key});

  @override
  State<DailyConsumeScreen> createState() => _DailyConsumeScreenState();
}

class _DailyConsumeScreenState extends State<DailyConsumeScreen> {
  final _quantityController = TextEditingController();

  Product? _product;
  double? _quantity;

  final _storage = ConsumptionStorage();

  /// tout l'historique
  List<ConsumptionEntry> _entries = [];

  /// aujourd'hui
  List<ConsumptionEntry> get _todayEntries {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return _entries.where((entry) => entry.dayKey == today).toList();
  }

  double get _totalCalories =>
      _todayEntries.fold(0, (sum, entry) => sum + entry.calories);

  Macros get _totalMacros => Macros.sum(_todayEntries);

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final entries = await _storage.load();
    if (!mounted) return;
    setState(() => _entries = entries);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _onProductFound(Product product) {
    setState(() {
      _product = product;
      _quantity = null;
      _quantityController.clear();
    });
  }

  void _onQuantityChanged(String text) {
    setState(() => _quantity = double.tryParse(text.replaceAll(',', '.')));
  }

  Future<void> _addToDay() async {
    final product = _product;
    final quantity = _quantity;
    if (product == null || quantity == null || quantity <= 0) return;

    // On enregistre d'abord en base pour récupérer l'id de la ligne,
    // nécessaire pour pouvoir la supprimer ensuite.
    final entry = await _storage.insert(
      ConsumptionEntry.fromProduct(product, quantity),
    );
    if (!mounted) return;

    setState(() {
      _entries.add(entry);
      _product = null;
      _quantity = null;
      _quantityController.clear();
    });
  }

  void _removeEntry(ConsumptionEntry entry) {
    setState(() => _entries.remove(entry));
    _storage.delete(entry);
  }

  Future<void> _pickFromLikes() async {
    final products = context.read<LikedModel>().items;

    final product = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Mes likes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  children: [
                    for (final product in products)
                      ProductCard(
                        product: product,
                        onTap: () => Navigator.pop(context, product),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (product != null) _onProductFound(product);
  }

  void _openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HistoryScreen(entries: _entries)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    final quantity = _quantity;
    final canAdd = quantity != null && quantity > 0;
    // watch : le bouton s'active dès qu'un produit est liké
    final hasLikes = context.watch<LikedModel>().count > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ma consommation du jour'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historique',
            onPressed: _openHistory,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Total de la journée ---
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text("Total aujourd'hui"),
                  Text(
                    '${_totalCalories.round()} kcal',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  MacrosRow(macros: _totalMacros),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // --- Ajouter un produit ---
          BarcodeInput(onProductFound: _onProductFound),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: hasLikes ? _pickFromLikes : null,
            icon: const Icon(Icons.thumb_up),
            label: Text(
              hasLikes
                  ? 'Choisir parmi mes likes'
                  : 'Aucun produit liké pour le moment',
            ),
          ),
          if (product != null) ...[
            const SizedBox(height: 24),
            ProductCard(product: product),
            const SizedBox(height: 16),
            if (product.kcal100g == null)
              const Text(
                'Les calories de ce produit ne sont pas renseignées.',
                textAlign: TextAlign.center,
              )
            else ...[
              TextField(
                controller: _quantityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Quantité',
                  suffixText: 'g',
                ),
                onChanged: _onQuantityChanged,
              ),
              const SizedBox(height: 16),
              Text(
                _caloriesText(product.kcal100g!),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (quantity != null) ...[
                const SizedBox(height: 8),
                if (product.hasMacros)
                  MacrosRow(macros: Macros.fromProduct(product, quantity))
                else
                  const Text(
                    'Macros non renseignées pour ce produit.',
                    textAlign: TextAlign.center,
                  ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: canAdd ? _addToDay : null,
                icon: const Icon(Icons.add),
                label: const Text('Ajouter à ma journée'),
              ),
            ],
          ],

          // --- Liste de la journée ---
          const SizedBox(height: 32),
          Text(
            'Consommé aujourd\'hui',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (_todayEntries.isEmpty)
            const Text('Rien pour le moment.')
          else
            for (final entry in _todayEntries)
              ListTile(
                title: Text(
                  entry.product.name ?? 'Produit sans nom',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${entry.grams.round()} g · ${entry.calories.round()} kcal\n'
                  '${entry.macros.shortText}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _removeEntry(entry),
                ),
              ),
        ],
      ),
    );
  }

  String _caloriesText(double kcal100g) {
    final quantity = _quantity;
    if (quantity == null) return 'Entrez une quantité';

    final calories = kcal100g * quantity / 100;
    return '${calories.round()} kcal';
  }
}
