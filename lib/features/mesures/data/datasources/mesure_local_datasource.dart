import 'package:hive/hive.dart';
import '../../domain/entities/mesure.dart';

abstract class MesureLocalDataSource {
  Future<void> cacheMesures(List<Mesure> mesures);
  Future<List<Mesure>> getCachedMesures();
  Future<void> addLocalMesure(Mesure mesure);
  Future<void> updateLocalMesure(Mesure mesure);
  Future<void> deleteLocalMesure(String id);
  Future<void> clear();
}

class MesureLocalDataSourceImpl implements MesureLocalDataSource {
  static const boxName = 'mesures_box';

  @override
  Future<void> cacheMesures(List<Mesure> mesures) async {
    final box = Hive.box<Map>(boxName);
    await box.clear();
    for (var mesure in mesures) {
      await box.put(mesure.id, mesure.toJson());
    }
  }

  @override
  Future<List<Mesure>> getCachedMesures() async {
    final box = Hive.box<Map>(boxName);
    return box.values
        .cast<Map>()
        .map((json) => Mesure.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  @override
  Future<void> addLocalMesure(Mesure mesure) async {
    final box = Hive.box<Map>(boxName);
    await box.put(mesure.id, mesure.toJson());
  }

  @override
  Future<void> updateLocalMesure(Mesure mesure) async {
    final box = Hive.box<Map>(boxName);
    await box.put(mesure.id, mesure.toJson());
  }

  @override
  Future<void> deleteLocalMesure(String id) async {
    final box = Hive.box<Map>(boxName);
    await box.delete(id);
  }

  @override
  Future<void> clear() async {
    final box = await Hive.openBox<Map>(boxName);
    await box.clear();
  }
}
