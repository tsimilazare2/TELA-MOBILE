import '../../domain/entities/couture_mesures.dart';
import '../../domain/entities/couture_type.dart';
import '../../domain/entities/mesure_definition.dart';
import '../../domain/entities/tissu_type.dart';

/// Données par défaut du référentiel de couture, insérées dans Hive au
/// premier lancement. Elles servent uniquement d'amorce : une fois en base,
/// elles peuvent être modifiées sans changer le code.
class ReferentielSeedData {
  ReferentielSeedData._();

  static const mesures = <MesureDefinition>[
    MesureDefinition(id: 'tour_poitrine', nom: 'Tour poitrine', unite: 'cm', ordre: 1),
    MesureDefinition(id: 'tour_taille', nom: 'Tour taille', unite: 'cm', ordre: 2),
    MesureDefinition(id: 'tour_bassin', nom: 'Tour bassin', unite: 'cm', ordre: 3),
    MesureDefinition(id: 'carrure', nom: 'Carrure', unite: 'cm', ordre: 4),
    MesureDefinition(id: 'tour_cou', nom: 'Tour cou', unite: 'cm', ordre: 5),
    MesureDefinition(id: 'tour_bras', nom: 'Tour bras', unite: 'cm', ordre: 6),
    MesureDefinition(id: 'tour_poignet', nom: 'Tour poignet', unite: 'cm', ordre: 7),
    MesureDefinition(id: 'longueur_manche', nom: 'Longueur manche', unite: 'cm', ordre: 8),
    MesureDefinition(id: 'longueur_robe', nom: 'Longueur robe', unite: 'cm', ordre: 9),
    MesureDefinition(id: 'longueur_pantalon', nom: 'Longueur pantalon', unite: 'cm', ordre: 10),
    MesureDefinition(id: 'entrejambe', nom: 'Entrejambe', unite: 'cm', ordre: 11),
    MesureDefinition(id: 'tour_cuisse', nom: 'Tour cuisse', unite: 'cm', ordre: 12),
    MesureDefinition(id: 'tour_genou', nom: 'Tour genou', unite: 'cm', ordre: 13),
    MesureDefinition(id: 'tour_mollet', nom: 'Tour mollet', unite: 'cm', ordre: 14),
    MesureDefinition(id: 'tour_cheville', nom: 'Tour cheville', unite: 'cm', ordre: 15),
    MesureDefinition(id: 'hauteur_poitrine', nom: 'Hauteur poitrine', unite: 'cm', ordre: 16),
    MesureDefinition(id: 'ecart_poitrine', nom: 'Écart poitrine', unite: 'cm', ordre: 17),
    MesureDefinition(id: 'longueur_boubou', nom: 'Longueur boubou', unite: 'cm', ordre: 18),
    MesureDefinition(id: 'longueur_chemise', nom: 'Longueur chemise', unite: 'cm', ordre: 19),
    MesureDefinition(id: 'longueur_jupe', nom: 'Longueur jupe', unite: 'cm', ordre: 20),
    MesureDefinition(id: 'epaule', nom: 'Épaule', unite: 'cm', ordre: 21),
  ];

  static const coutureTypes = <CoutureType>[
    CoutureType(id: 'robe', nom: 'Robe', categorie: CoutureCategories.robe, genres: [Genres.femme, Genres.enfant], ordre: 1),
    CoutureType(id: 'kaba', nom: 'Kaba', categorie: CoutureCategories.traditionnel, genres: [Genres.femme], ordre: 2),
    CoutureType(id: 'chemise', nom: 'Chemise', categorie: CoutureCategories.haut, genres: [Genres.homme, Genres.femme, Genres.enfant, Genres.mixte], ordre: 3),
    CoutureType(id: 'pantalon', nom: 'Pantalon', categorie: CoutureCategories.bas, genres: [Genres.homme, Genres.femme, Genres.enfant, Genres.mixte], ordre: 4),
    CoutureType(id: 'jupe', nom: 'Jupe', categorie: CoutureCategories.bas, genres: [Genres.femme, Genres.enfant], ordre: 5),
    CoutureType(id: 'boubou', nom: 'Boubou', categorie: CoutureCategories.traditionnel, genres: [Genres.homme, Genres.femme, Genres.mixte], ordre: 6),
    CoutureType(id: 'costume', nom: 'Costume', categorie: CoutureCategories.ensemble, genres: [Genres.homme], ordre: 7),
    CoutureType(id: 'caftan', nom: 'Caftan', categorie: CoutureCategories.traditionnel, genres: [Genres.femme, Genres.mixte], ordre: 8),
    CoutureType(id: 'tunique', nom: 'Tunique', categorie: CoutureCategories.haut, genres: [Genres.homme, Genres.femme, Genres.mixte], ordre: 9),
    CoutureType(id: 'polo', nom: 'Polo', categorie: CoutureCategories.haut, genres: [Genres.homme, Genres.femme, Genres.enfant, Genres.mixte], ordre: 10),
    CoutureType(id: 'veste', nom: 'Veste', categorie: CoutureCategories.haut, genres: [Genres.homme, Genres.femme, Genres.mixte], ordre: 11),
    CoutureType(id: 'ensemble_homme', nom: 'Ensemble Homme', categorie: CoutureCategories.ensemble, genres: [Genres.homme], ordre: 12),
    CoutureType(id: 'ensemble_femme', nom: 'Ensemble Femme', categorie: CoutureCategories.ensemble, genres: [Genres.femme], ordre: 13),
    CoutureType(id: 'grand_boubou', nom: 'Grand Boubou', categorie: CoutureCategories.traditionnel, genres: [Genres.homme], ordre: 14),
    CoutureType(id: 'habit_enfant', nom: 'Habit Enfant', categorie: CoutureCategories.ensemble, genres: [Genres.enfant], ordre: 15),
    CoutureType(id: 'retouche', nom: 'Retouche', categorie: CoutureCategories.haut, genres: [Genres.homme, Genres.femme, Genres.enfant, Genres.mixte], ordre: 16),
  ];

  static const tissus = <TissuType>[
    TissuType(id: 'wax', nom: 'Wax', ordre: 1),
    TissuType(id: 'super_wax', nom: 'Super Wax', ordre: 2),
    TissuType(id: 'vlisco', nom: 'Vlisco', ordre: 3),
    TissuType(id: 'fancy', nom: 'Fancy', ordre: 4),
    TissuType(id: 'java', nom: 'Java', ordre: 5),
    TissuType(id: 'basin', nom: 'Basin', ordre: 6),
    TissuType(id: 'basin_riche', nom: 'Basin Riche', ordre: 7),
    TissuType(id: 'ndop', nom: 'Ndop', ordre: 8),
    TissuType(id: 'toghu', nom: 'Toghu', ordre: 9),
    TissuType(id: 'dentelle', nom: 'Dentelle', ordre: 10),
    TissuType(id: 'brocart', nom: 'Brocart', ordre: 11),
    TissuType(id: 'satin', nom: 'Satin', ordre: 12),
    TissuType(id: 'jean', nom: 'Jean', ordre: 13),
    TissuType(id: 'lin', nom: 'Lin', ordre: 14),
    TissuType(id: 'soie', nom: 'Soie', ordre: 15),
    TissuType(id: 'velours', nom: 'Velours', ordre: 16),
    TissuType(id: 'mousseline', nom: 'Mousseline', ordre: 17),
    TissuType(id: 'organza', nom: 'Organza', ordre: 18),
    TissuType(id: 'autre', nom: 'Autre', ordre: 19),
  ];

  static const coutureMesures = <CoutureMesures>[
    CoutureMesures(coutureTypeId: 'robe', mesureIds: [
      'tour_poitrine', 'tour_taille', 'tour_bassin', 'carrure',
      'longueur_robe', 'longueur_manche', 'hauteur_poitrine', 'ecart_poitrine',
    ]),
    CoutureMesures(coutureTypeId: 'kaba', mesureIds: [
      'tour_poitrine', 'tour_taille', 'tour_bassin', 'carrure',
      'longueur_robe', 'longueur_manche',
    ]),
    CoutureMesures(coutureTypeId: 'chemise', mesureIds: [
      'tour_cou', 'carrure', 'tour_poitrine', 'longueur_manche',
      'tour_poignet', 'longueur_chemise',
    ]),
    CoutureMesures(coutureTypeId: 'pantalon', mesureIds: [
      'tour_taille', 'tour_bassin', 'tour_cuisse', 'entrejambe',
      'longueur_pantalon',
    ]),
    CoutureMesures(coutureTypeId: 'jupe', mesureIds: [
      'tour_taille', 'tour_bassin', 'longueur_jupe',
    ]),
    CoutureMesures(coutureTypeId: 'boubou', mesureIds: [
      'tour_poitrine', 'carrure', 'longueur_boubou', 'longueur_manche',
      'tour_bras',
    ]),
    CoutureMesures(coutureTypeId: 'costume', mesureIds: [
      'tour_cou', 'carrure', 'tour_poitrine', 'tour_taille', 'longueur_manche',
      'tour_bassin', 'tour_cuisse', 'entrejambe', 'longueur_pantalon',
    ]),
    CoutureMesures(coutureTypeId: 'caftan', mesureIds: [
      'tour_poitrine', 'carrure', 'longueur_boubou', 'longueur_manche',
    ]),
    CoutureMesures(coutureTypeId: 'tunique', mesureIds: [
      'tour_poitrine', 'carrure', 'longueur_chemise', 'longueur_manche',
    ]),
    CoutureMesures(coutureTypeId: 'polo', mesureIds: [
      'tour_poitrine', 'carrure', 'longueur_chemise', 'longueur_manche',
      'tour_bras',
    ]),
    CoutureMesures(coutureTypeId: 'veste', mesureIds: [
      'tour_poitrine', 'tour_taille', 'carrure', 'longueur_manche', 'epaule',
    ]),
    CoutureMesures(coutureTypeId: 'ensemble_homme', mesureIds: [
      'tour_cou', 'carrure', 'tour_poitrine', 'longueur_chemise',
      'longueur_manche', 'tour_taille', 'tour_bassin', 'tour_cuisse',
      'entrejambe', 'longueur_pantalon',
    ]),
    CoutureMesures(coutureTypeId: 'ensemble_femme', mesureIds: [
      'tour_poitrine', 'tour_taille', 'tour_bassin', 'carrure',
      'hauteur_poitrine', 'ecart_poitrine', 'longueur_manche',
      'longueur_chemise', 'longueur_jupe',
    ]),
    CoutureMesures(coutureTypeId: 'grand_boubou', mesureIds: [
      'tour_poitrine', 'carrure', 'longueur_boubou', 'longueur_manche',
      'tour_bras', 'tour_taille', 'tour_bassin', 'longueur_pantalon',
    ]),
    CoutureMesures(coutureTypeId: 'habit_enfant', mesureIds: [
      'tour_poitrine', 'tour_taille', 'carrure', 'longueur_chemise',
      'longueur_manche', 'longueur_pantalon',
    ]),
    CoutureMesures(coutureTypeId: 'retouche', mesureIds: []),
  ];
}
