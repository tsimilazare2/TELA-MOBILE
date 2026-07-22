import '../../domain/entities/couture_type.dart';
import '../../domain/entities/mesure_definition.dart';
import '../../domain/entities/tissu_type.dart';
import '../datasources/referentiel_local_datasource.dart';

/// Référentiel de couture : types de couture, tissus, définitions de mesures
/// et mesures requises par type de couture.
abstract class ReferentielRepository {
  Future<List<CoutureType>> getCoutureTypes();
  Future<List<TissuType>> getTissus();
  Future<List<MesureDefinition>> getMesureDefinitions();

  /// Retourne les définitions de mesures nécessaires pour un type de couture,
  /// dans l'ordre configuré pour ce type.
  Future<List<MesureDefinition>> getMesuresForCoutureType(String coutureTypeId);
}

class ReferentielRepositoryImpl implements ReferentielRepository {
  final ReferentielLocalDataSource localDataSource;

  ReferentielRepositoryImpl({required this.localDataSource});

  @override
  Future<List<CoutureType>> getCoutureTypes() {
    return localDataSource.getCoutureTypes();
  }

  @override
  Future<List<TissuType>> getTissus() {
    return localDataSource.getTissus();
  }

  @override
  Future<List<MesureDefinition>> getMesureDefinitions() {
    return localDataSource.getMesureDefinitions();
  }

  @override
  Future<List<MesureDefinition>> getMesuresForCoutureType(
    String coutureTypeId,
  ) async {
    final association = await localDataSource.getCoutureMesures(coutureTypeId);
    if (association == null) return [];

    final definitions = await localDataSource.getMesureDefinitions();
    final definitionsById = {
      for (final definition in definitions) definition.id: definition,
    };

    return association.mesureIds
        .map((id) => definitionsById[id])
        .whereType<MesureDefinition>()
        .toList();
  }
}
