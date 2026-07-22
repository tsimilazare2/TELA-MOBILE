enum CommandeStatut { enregistree, enCours, terminee, livree, annulee }

class Commande {
  final String id;
  final String couturierId;
  final String clientId;
  final String clientNom; // Nouveau champ pour le nom du client
  final DateTime date;
  final String typeCouture;
  final String tissu;
  final int prix;
  final CommandeStatut statut;
  final DateTime? dateLivraisonPrevue;

  /// Notes libres sur la commande.
  final String? description;

  /// Genre du vêtement : Homme, Femme, Enfant ou Mixte.
  final String genre;

  /// Catégorie du vêtement : Haut, Bas, Ensemble, Robe, Traditionnel.
  final String categorie;

  /// Couleur du tissu choisie par le client.
  final String couleur;

  /// Nombre de pièces à confectionner.
  final int quantite;

  /// Avance versée par le client (FCFA).
  final int avance;

  /// Chemin local de la photo du modèle choisi.
  final String? photoPath;

  Commande({
    required this.id,
    required this.couturierId,
    required this.clientId,
    required this.clientNom,
    required this.date,
    required this.typeCouture,
    required this.tissu,
    required this.prix,
    required this.statut,
    this.dateLivraisonPrevue,
    this.description,
    this.genre = '',
    this.categorie = '',
    this.couleur = '',
    this.quantite = 1,
    this.avance = 0,
    this.photoPath,
  });

  /// Reste à payer par le client (prix total - avance).
  int get reste => prix - avance;

  Commande copyWith({
    String? id,
    String? couturierId,
    String? clientId,
    String? clientNom,
    DateTime? date,
    String? typeCouture,
    String? tissu,
    int? prix,
    CommandeStatut? statut,
    DateTime? dateLivraisonPrevue,
    String? description,
    String? genre,
    String? categorie,
    String? couleur,
    int? quantite,
    int? avance,
    String? photoPath,
  }) {
    return Commande(
      id: id ?? this.id,
      couturierId: couturierId ?? this.couturierId,
      clientId: clientId ?? this.clientId,
      clientNom: clientNom ?? this.clientNom,
      date: date ?? this.date,
      typeCouture: typeCouture ?? this.typeCouture,
      tissu: tissu ?? this.tissu,
      prix: prix ?? this.prix,
      statut: statut ?? this.statut,
      dateLivraisonPrevue: dateLivraisonPrevue ?? this.dateLivraisonPrevue,
      description: description ?? this.description,
      genre: genre ?? this.genre,
      categorie: categorie ?? this.categorie,
      couleur: couleur ?? this.couleur,
      quantite: quantite ?? this.quantite,
      avance: avance ?? this.avance,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}
