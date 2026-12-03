import 'package:food_app/models/consumption_entry.dart';
import 'package:material_ui/material_ui.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.entries});

  final List<ConsumptionEntry> entries;

  @override
  Widget build(BuildContext context) {
    final Map<String, List<ConsumptionEntry>> byDay = {};
    for (final entry in entries) {
      byDay.putIfAbsent(entry.dayKey, () => []).add(entry);
    }

    final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: days.isEmpty
          ? const Center(child: Text('Aucun historique pour le moment.'))
          : ListView(
              children: [
                for (final day in days)
                  ExpansionTile(
                    title: Text(_formatDay(day)),
                    subtitle: Text(
                      '${_total(byDay[day]!).round()} kcal · '
                      '${Macros.sum(byDay[day]!).shortText}',
                    ),
                    children: [
                      for (final entry in byDay[day]!)
                        ListTile(
                          title: Text(
                            entry.product.name ?? 'Produit sans nom',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${entry.grams.round()} g · '
                            '${entry.calories.round()} kcal\n'
                            '${entry.macros.shortText}',
                          ),
                        ),
                    ],
                  ),
              ],
            ),
    );
  }

  double _total(List<ConsumptionEntry> dayEntries) =>
      dayEntries.fold(0, (sum, entry) => sum + entry.calories);

  String _formatDay(String dayKey) {
    final parts = dayKey.split('-');
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }
}
