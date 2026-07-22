/// Association entre un type de couture et la liste ordonnée des mesures
/// nécessaires pour ce type.
///
/// Exemple : Chemise -> [tour_cou, carrure, tour_poitrine, longueur_manche, tour_poignet]
///
/// Le formulaire des mesures d'une commande se construit automatiquement
/// à partir de cette configuration, stockée dans Hive.
class CoutureMesures {
  final String coutureTypeId;
  final List<String> mesureIds;

  const CoutureMesures({
    required this.coutureTypeId,
    required this.mesureIds,
  });

  CoutureMesures copyWith({String? coutureTypeId, List<String>? mesureIds}) {
    return CoutureMesures(
      coutureTypeId: coutureTypeId ?? this.coutureTypeId,
      mesureIds: mesureIds ?? this.mesureIds,
    );
  }

  Map<String, dynamic> toJson() => {
        'coutureTypeId': coutureTypeId,
        'mesureIds': mesureIds,
      };

  factory CoutureMesures.fromJson(Map<String, dynamic> json) {
    return CoutureMesures(
      coutureTypeId: json['coutureTypeId'] ?? '',
      mesureIds: (json['mesureIds'] as List<dynamic>?)
              ?.map((id) => id.toString())
              .toList() ??
          const [],
    );
  }
}
