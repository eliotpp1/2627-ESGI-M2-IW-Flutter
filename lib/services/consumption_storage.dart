import 'dart:convert';

import 'package:food_app/models/consumption_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sauvegarde l'historique de consommation sur l'appareil.
/// Toute la liste est stockée sous forme de texte JSON, sous une seule clé.
class ConsumptionStorage {
  static const _key = 'consumption_entries';

  Future<List<ConsumptionEntry>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_key);
      if (text == null) return [];

      final list = jsonDecode(text) as List<dynamic>;
      return list
          .map(
            (item) => ConsumptionEntry.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> save(List<ConsumptionEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(entries.map((entry) => entry.toJson()).toList());
    await prefs.setString(_key, text);
  }
}
