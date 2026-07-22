import 'package:hive/hive.dart';

import '../../domain/entities/couture_mesures.dart';
import '../../domain/entities/couture_type.dart';
import '../../domain/entities/mesure_definition.dart';
import '../../domain/entities/tissu_type.dart';
import 'referentiel_seed_data.dart';

/// Accès local (Hive) au référentiel de couture :
/// définitions de mesures, types de couture, tissus et associations
/// type de couture -> mesures.
///
/// Les données sont stockées en JSON (Box de Map) et peuvent donc être
/// modifiées ultérieurement sans changer le code.
abstract class ReferentielLocalDataSource {
  Future<List<MesureDefinition>> getMesureDefinitions();
  Future<List<CoutureType>> getCoutureTypes();
  Future<List<TissuType>> getTissus();
  Future<CoutureMesures?> getCoutureMesures(String coutureTypeId);

  Future<void> saveMesureDefinition(MesureDefinition mesure);
  Future<void> saveCoutureType(CoutureType type);
  Future<void> saveTissu(TissuType tissu);
  Future<void> saveCoutureMesures(CoutureMesures association);

  /// Insère les données par défaut si les boxes sont vides
  /// (premier lancement de l'application).
  Future<void> seedDefaultsIfEmpty();
}

class ReferentielLocalDataSourceImpl implements ReferentielLocalDataSource {
  static const mesuresBoxName = 'mesures_definitions_box';
  static const coutureTypesBoxName = 'couture_types_box';
  static const tissusBoxName = 'tissus_box';
  static const coutureMesuresBoxName = 'couture_mesures_box';

  Box<Map> get _mesuresBox => Hive.box<Map>(mesuresBoxName);
  Box<Map> get _coutureTypesBox => Hive.box<Map>(coutureTypesBoxName);
  Box<Map> get _tissusBox => Hive.box<Map>(tissusBoxName);
  Box<Map> get _coutureMesuresBox => Hive.box<Map>(coutureMesuresBoxName);

  @override
  Future<List<MesureDefinition>> getMesureDefinitions() async {
    final mesures = _mesuresBox.values
        .map((json) => MesureDefinition.fromJson(Map<String, dynamic>.from(json)))
        .toList()
      ..sort((a, b) => a.ordre.compareTo(b.ordre));
    return mesures;
  }

  @override
  Future<List<CoutureType>> getCoutureTypes() async {
    final types = _coutureTypesBox.values
        .map((json) => CoutureType.fromJson(Map<String, dynamic>.from(json)))
        .toList()
      ..sort((a, b) => a.ordre.compareTo(b.ordre));
    return types;
  }

  @override
  Future<List<TissuType>> getTissus() async {
    final tissus = _tissusBox.values
        .map((json) => TissuType.fromJson(Map<String, dynamic>.from(json)))
        .toList()
      ..sort((a, b) => a.ordre.compareTo(b.ordre));
    return tissus;
  }

  @override
  Future<CoutureMesures?> getCoutureMesures(String coutureTypeId) async {
    final json = _coutureMesuresBox.get(coutureTypeId);
    if (json == null) return null;
    return CoutureMesures.fromJson(Map<String, dynamic>.from(json));
  }

  @override
  Future<void> saveMesureDefinition(MesureDefinition mesure) async {
    await _mesuresBox.put(mesure.id, mesure.toJson());
  }

  @override
  Future<void> saveCoutureType(CoutureType type) async {
    await _coutureTypesBox.put(type.id, type.toJson());
  }

  @override
  Future<void> saveTissu(TissuType tissu) async {
    await _tissusBox.put(tissu.id, tissu.toJson());
  }

  @override
  Future<void> saveCoutureMesures(CoutureMesures association) async {
    await _coutureMesuresBox.put(association.coutureTypeId, association.toJson());
  }

  @override
  Future<void> seedDefaultsIfEmpty() async {
    if (_mesuresBox.isEmpty) {
      for (final mesure in ReferentielSeedData.mesures) {
        await _mesuresBox.put(mesure.id, mesure.toJson());
      }
    }
    if (_coutureTypesBox.isEmpty) {
      for (final type in ReferentielSeedData.coutureTypes) {
        await _coutureTypesBox.put(type.id, type.toJson());
      }
    }
    if (_tissusBox.isEmpty) {
      for (final tissu in ReferentielSeedData.tissus) {
        await _tissusBox.put(tissu.id, tissu.toJson());
      }
    }
    if (_coutureMesuresBox.isEmpty) {
      for (final association in ReferentielSeedData.coutureMesures) {
        await _coutureMesuresBox.put(
          association.coutureTypeId,
          association.toJson(),
        );
      }
    }
  }
}
