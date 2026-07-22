import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/referentiel_local_datasource.dart';
import '../../data/repositories/referentiel_repository_impl.dart';
import '../../domain/entities/couture_type.dart';
import '../../domain/entities/mesure_definition.dart';
import '../../domain/entities/tissu_type.dart';

// Datasource
final referentielLocalDataSourceProvider =
    Provider<ReferentielLocalDataSource>((ref) {
  return ReferentielLocalDataSourceImpl();
});

// Repository
final referentielRepositoryProvider = Provider<ReferentielRepository>((ref) {
  return ReferentielRepositoryImpl(
    localDataSource: ref.watch(referentielLocalDataSourceProvider),
  );
});

/// Types de couture disponibles (Robe, Chemise, Pantalon, Boubou...).
final coutureTypesProvider = FutureProvider<List<CoutureType>>((ref) async {
  final repo = ref.watch(referentielRepositoryProvider);
  return repo.getCoutureTypes();
});

/// Types de tissus disponibles (Wax, Basin, Dentelle...).
final tissusProvider = FutureProvider<List<TissuType>>((ref) async {
  final repo = ref.watch(referentielRepositoryProvider);
  return repo.getTissus();
});

/// Toutes les définitions de mesures du référentiel.
final mesureDefinitionsProvider =
    FutureProvider<List<MesureDefinition>>((ref) async {
  final repo = ref.watch(referentielRepositoryProvider);
  return repo.getMesureDefinitions();
});

/// Mesures nécessaires pour un type de couture donné.
/// C'est ce provider qui pilote la construction dynamique du formulaire.
final mesuresForCoutureTypeProvider =
    FutureProvider.family<List<MesureDefinition>, String>(
        (ref, coutureTypeId) async {
  final repo = ref.watch(referentielRepositoryProvider);
  return repo.getMesuresForCoutureType(coutureTypeId);
});
