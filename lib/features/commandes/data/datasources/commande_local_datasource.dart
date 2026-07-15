import 'package:hive/hive.dart';
import '../models/commande_model.dart';

abstract class CommandeLocalDataSource {
  Future<void> cacheCommandes(List<CommandeModel> commandes);
  Future<List<CommandeModel>> getCachedCommandes();
  Future<CommandeModel?> getCommandeById(String id);
  Future<void> addLocalCommande(CommandeModel commande);
  Future<void> updateLocalCommande(CommandeModel commande);
  Future<void> deleteLocalCommande(String id);
  Future<void> clear();
}

class CommandeLocalDataSourceImpl implements CommandeLocalDataSource {
  static const boxName = 'commandes_box';

  @override
  Future<void> cacheCommandes(List<CommandeModel> commandes) async {
    final box = Hive.box<CommandeModel>(boxName);
    await box.clear();
    for (var commande in commandes) {
      await box.put(commande.id, commande);
    }
  }

  @override
  Future<List<CommandeModel>> getCachedCommandes() async {
    final box = Hive.box<CommandeModel>(boxName);
    return box.values.toList();
  }

  @override
  Future<CommandeModel?> getCommandeById(String id) async {
    final box = Hive.box<CommandeModel>(boxName);
    return box.get(id);
  }

  @override
  Future<void> addLocalCommande(CommandeModel commande) async {
    final box = Hive.box<CommandeModel>(boxName);
    await box.put(commande.id, commande);
  }

  @override
  Future<void> updateLocalCommande(CommandeModel commande) async {
    final box = Hive.box<CommandeModel>(boxName);
    await box.put(commande.id, commande);
  }

  @override
  Future<void> deleteLocalCommande(String id) async {
    final box = Hive.box<CommandeModel>(boxName);
    await box.delete(id);
  }

  @override
  Future<void> clear() async {
    final box = Hive.box<CommandeModel>(boxName);
    await box.clear();
  }
}
