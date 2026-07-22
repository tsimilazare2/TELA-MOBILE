/// Genres cibles d'un vêtement.
class Genres {
  static const homme = 'Homme';
  static const femme = 'Femme';
  static const enfant = 'Enfant';
  static const mixte = 'Mixte';

  static const values = [homme, femme, enfant, mixte];
}

/// Catégories de vêtements.
class CoutureCategories {
  static const haut = 'Haut';
  static const bas = 'Bas';
  static const ensemble = 'Ensemble';
  static const robe = 'Robe';
  static const traditionnel = 'Traditionnel';

  static const values = [haut, bas, ensemble, robe, traditionnel];
}

/// Type de couture (référentiel) : Robe, Chemise, Pantalon, Boubou...
///
/// Chaque type est rattaché à une catégorie et aux genres pour lesquels
/// il est proposé. Les données sont stockées dans Hive et modifiables
/// sans changer le code.
class CoutureType {
  final String id;
  final String nom;
  final String categorie;
  final List<String> genres;
  final int ordre;

  const CoutureType({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.genres,
    required this.ordre,
  });

  CoutureType copyWith({
    String? id,
    String? nom,
    String? categorie,
    List<String>? genres,
    int? ordre,
  }) {
    return CoutureType(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      categorie: categorie ?? this.categorie,
      genres: genres ?? this.genres,
      ordre: ordre ?? this.ordre,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'categorie': categorie,
        'genres': genres,
        'ordre': ordre,
      };

  factory CoutureType.fromJson(Map<String, dynamic> json) {
    return CoutureType(
      id: json['id'] ?? '',
      nom: json['nom'] ?? '',
      categorie: json['categorie'] ?? '',
      genres: (json['genres'] as List<dynamic>?)
              ?.map((genre) => genre.toString())
              .toList() ??
          const [Genres.mixte],
      ordre: json['ordre'] is num ? (json['ordre'] as num).toInt() : 0,
    );
  }
}
