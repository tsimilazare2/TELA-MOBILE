import 'package:hive/hive.dart';

import '../../domain/entities/commande_mesure.dart';

/// Accès local (Hive) aux valeurs de mesures enregistrées pour les commandes.
abstract class CommandeMesureLocalDataSource {
  Future<List<CommandeMesure>> getByCommandeId(String commandeId);
  Future<void> saveAll(List<CommandeMesure> mesures);
  Future<void> deleteByCommandeId(String commandeId);
}

class CommandeMesureLocalDataSourceImpl implements CommandeMesureLocalDataSource {
  static const boxName = 'commande_mesures_box';

  Box<Map> get _box => Hive.box<Map>(boxName);

  @override
  Future<List<CommandeMesure>> getByCommandeId(String commandeId) async {
    return _box.values
        .map((json) => CommandeMesure.fromJson(Map<String, dynamic>.from(json)))
        .where((mesure) => mesure.commandeId == commandeId)
        .toList();
  }

  @override
  Future<void> saveAll(List<CommandeMesure> mesures) async {
    for (final mesure in mesures) {
      await _box.put(mesure.id, mesure.toJson());
    }
  }

  @override
  Future<void> deleteByCommandeId(String commandeId) async {
    final keysToDelete = _box.keys.where((key) {
      final json = _box.get(key);
      return json != null && json['commandeId'] == commandeId;
    }).toList();
    await _box.deleteAll(keysToDelete);
  }
}
