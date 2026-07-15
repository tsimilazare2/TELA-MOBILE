import 'package:hive/hive.dart';
import '../../domain/entities/livraison.dart';
import '../models/livraison_model.dart';

abstract class LivraisonLocalDataSource {
  Future<void> cacheLivraisons(List<Livraison> livraisons);
  Future<List<Livraison>> getCachedLivraisons();
  Future<void> addLocalLivraison(Livraison livraison);
  Future<void> updateLocalLivraison(Livraison livraison);
  Future<void> deleteLocalLivraison(String id);
  Future<void> clear();
}

class LivraisonLocalDataSourceImpl implements LivraisonLocalDataSource {
  static const boxName = 'livraisons_box';

  @override
  Future<void> cacheLivraisons(List<Livraison> livraisons) async {
    final box = Hive.box<LivraisonModel>(boxName);
    await box.clear();
    for (var livraison in livraisons) {
      await box.put(livraison.id, LivraisonModel.fromEntity(livraison));
    }
  }

  @override
  Future<List<Livraison>> getCachedLivraisons() async {
    final box = Hive.box<LivraisonModel>(boxName);
    return box.values.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> addLocalLivraison(Livraison livraison) async {
    final box = Hive.box<LivraisonModel>(boxName);
    await box.put(livraison.id, LivraisonModel.fromEntity(livraison));
  }

  @override
  Future<void> updateLocalLivraison(Livraison livraison) async {
    final box = Hive.box<LivraisonModel>(boxName);
    await box.put(livraison.id, LivraisonModel.fromEntity(livraison));
  }

  @override
  Future<void> deleteLocalLivraison(String id) async {
    final box = Hive.box<LivraisonModel>(boxName);
    await box.delete(id);
  }

  @override
  Future<void> clear() async {
    final box = Hive.box<LivraisonModel>(boxName);
    await box.clear();
  }
}
