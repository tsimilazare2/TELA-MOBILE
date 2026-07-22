/// Type de tissu (référentiel) : Wax, Basin, Dentelle...
///
/// Stocké dans Hive, modifiable sans changer le code.
class TissuType {
  final String id;
  final String nom;
  final int ordre;

  const TissuType({
    required this.id,
    required this.nom,
    required this.ordre,
  });

  TissuType copyWith({String? id, String? nom, int? ordre}) {
    return TissuType(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      ordre: ordre ?? this.ordre,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'ordre': ordre,
      };

  factory TissuType.fromJson(Map<String, dynamic> json) {
    return TissuType(
      id: json['id'] ?? '',
      nom: json['nom'] ?? '',
      ordre: json['ordre'] is num ? (json['ordre'] as num).toInt() : 0,
    );
  }
}
