import 'package:hive/hive.dart';
import '../../domain/entities/rendezvous.dart';
import '../models/rendezvous_model.dart';

abstract class RendezVousLocalDataSource {
  Future<void> cacheRendezVous(List<RendezVous> rendezvous);
  Future<List<RendezVous>> getCachedRendezVous();
  Future<void> addLocalRendezVous(RendezVous rendezvous);
  Future<void> updateLocalRendezVous(RendezVous rendezvous);
  Future<void> deleteLocalRendezVous(String id);
  Future<void> clear();
}

class RendezVousLocalDataSourceImpl implements RendezVousLocalDataSource {
  static const boxName = 'rendezvous_box';

  @override
  Future<void> cacheRendezVous(List<RendezVous> rendezvous) async {
    final box = Hive.box<RendezVousModel>(boxName);
    await box.clear();
    for (var rv in rendezvous) {
      await box.put(rv.id, RendezVousModel.fromEntity(rv));
    }
  }

  @override
  Future<List<RendezVous>> getCachedRendezVous() async {
    final box = Hive.box<RendezVousModel>(boxName);
    return box.values.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> addLocalRendezVous(RendezVous rendezvous) async {
    final box = Hive.box<RendezVousModel>(boxName);
    await box.put(rendezvous.id, RendezVousModel.fromEntity(rendezvous));
  }

  @override
  Future<void> updateLocalRendezVous(RendezVous rendezvous) async {
    final box = Hive.box<RendezVousModel>(boxName);
    await box.put(rendezvous.id, RendezVousModel.fromEntity(rendezvous));
  }

  @override
  Future<void> deleteLocalRendezVous(String id) async {
    final box = Hive.box<RendezVousModel>(boxName);
    await box.delete(id);
  }

  @override
  Future<void> clear() async {
    final box = Hive.box<RendezVousModel>(boxName);
    await box.clear();
  }
}
