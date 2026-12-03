import 'package:food_app/models/consumption_entry.dart';
import 'package:food_app/services/app_database.dart';

/// Sauvegarde l'historique de consommation dans la table `consumption_entries`.
class ConsumptionStorage {
  static const _table = 'consumption_entries';

  Future<List<ConsumptionEntry>> load() async {
    try {
      final db = await AppDatabase.instance.database;
      final rows = await db.query(_table, orderBy: 'date');
      return rows.map(ConsumptionEntry.fromRow).toList();
    } catch (e) {
      return [];
    }
  }

  /// Ajoute l'entrée et la renvoie avec l'`id` donné par la base.
  Future<ConsumptionEntry> insert(ConsumptionEntry entry) async {
    final db = await AppDatabase.instance.database;
    final id = await db.insert(_table, entry.toRow());
    return entry.withId(id);
  }

  Future<void> delete(ConsumptionEntry entry) async {
    final id = entry.id;
    if (id == null) return;
    final db = await AppDatabase.instance.database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
