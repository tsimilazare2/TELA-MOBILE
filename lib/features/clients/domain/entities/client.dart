class Client {
  final String id;
  final String couturierId;
  final String nom;
  final String telephone;
  final String adresse;
  final DateTime dateEnregistrement;

  Client({
    required this.id,
    required this.couturierId,
    required this.nom,
    required this.telephone,
    required this.adresse,
    required this.dateEnregistrement,
  });

  Client copyWith({
    String? id,
    String? couturierId,
    String? nom,
    String? telephone,
    String? adresse,
    DateTime? dateEnregistrement,
  }) {
    return Client(
      id: id ?? this.id,
      couturierId: couturierId ?? this.couturierId,
      nom: nom ?? this.nom,
      telephone: telephone ?? this.telephone,
      adresse: adresse ?? this.adresse,
      dateEnregistrement: dateEnregistrement ?? this.dateEnregistrement,
    );
  }
}
