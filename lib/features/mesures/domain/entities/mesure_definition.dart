/// Définition d'une mesure de couture (référentiel).
///
/// Les mesures ne sont plus codées en dur dans les formulaires :
/// elles sont stockées dans Hive et peuvent être modifiées sans changer le code.
class MesureDefinition {
  final String id;
  final String nom;
  final String unite;
  final int ordre;

  const MesureDefinition({
    required this.id,
    required this.nom,
    required this.unite,
    required this.ordre,
  });

  MesureDefinition copyWith({
    String? id,
    String? nom,
    String? unite,
    int? ordre,
  }) {
    return MesureDefinition(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      unite: unite ?? this.unite,
      ordre: ordre ?? this.ordre,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'unite': unite,
        'ordre': ordre,
      };

  factory MesureDefinition.fromJson(Map<String, dynamic> json) {
    return MesureDefinition(
      id: json['id'] ?? '',
      nom: json['nom'] ?? '',
      unite: json['unite'] ?? 'cm',
      ordre: json['ordre'] is num ? (json['ordre'] as num).toInt() : 0,
    );
  }
}
