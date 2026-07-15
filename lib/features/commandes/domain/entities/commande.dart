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
  final String? description;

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
  });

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
    );
  }
}
