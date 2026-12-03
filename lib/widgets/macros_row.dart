import 'package:food_app/models/consumption_entry.dart';
import 'package:material_ui/material_ui.dart';

/// Protéines, glucides et lipides côte à côte, en grammes.
class MacrosRow extends StatelessWidget {
  const MacrosRow({super.key, required this.macros});

  final Macros macros;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _MacroValue(label: 'Protéines', grams: macros.proteins),
        _MacroValue(label: 'Glucides', grams: macros.carbs),
        _MacroValue(label: 'Lipides', grams: macros.fat),
      ],
    );
  }
}

class _MacroValue extends StatelessWidget {
  const _MacroValue({required this.label, required this.grams});

  final String label;
  final double grams;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text('${grams.round()} g', style: textTheme.titleLarge),
        Text(label, style: textTheme.bodySmall),
      ],
    );
  }
}
