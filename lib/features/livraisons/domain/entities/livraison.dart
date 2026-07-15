class Livraison {
  final String id;
  final String couturierId;
  final String commandeId;
  final String clientNom; // Nouveau champ pour le nom du client
  final DateTime dateLivraison;
  final String statut; // 'en_attente', 'en_cours', 'livree', 'annulee'
  final String? notes;
  final DateTime dateEnregistrement;

  Livraison({
    required this.id,
    required this.couturierId,
    required this.commandeId,
    required this.clientNom,
    required this.dateLivraison,
    required this.statut,
    required this.dateEnregistrement,
    this.notes,
  });

  Livraison copyWith({
    String? id,
    String? couturierId,
    String? commandeId,
    String? clientNom,
    DateTime? dateLivraison,
    String? statut,
    String? notes,
    DateTime? dateEnregistrement,
  }) {
    return Livraison(
      id: id ?? this.id,
      couturierId: couturierId ?? this.couturierId,
      commandeId: commandeId ?? this.commandeId,
      clientNom: clientNom ?? this.clientNom,
      dateLivraison: dateLivraison ?? this.dateLivraison,
      statut: statut ?? this.statut,
      dateEnregistrement: dateEnregistrement ?? this.dateEnregistrement,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'couturierId': couturierId,
        'commandeId': commandeId,
        'clientNom': clientNom,
        'dateLivraison': dateLivraison.toIso8601String(),
        'statut': statut,
        'notes': notes,
        'dateEnregistrement': dateEnregistrement.toIso8601String(),
      };

  factory Livraison.fromJson(Map<String, dynamic> json) {
    return Livraison(
      id: json['id'] ?? '',
      couturierId: json['couturierId'] ?? '',
      commandeId: json['commandeId'] ?? '',
      clientNom: json['clientNom'] ?? '',
      dateLivraison: json['dateLivraison'] is DateTime
          ? json['dateLivraison']
          : DateTime.parse(
              json['dateLivraison'] ?? DateTime.now().toIso8601String()),
      statut: json['statut'] ?? 'en_attente',
      notes: json['notes'],
      dateEnregistrement: json['dateEnregistrement'] is DateTime
          ? json['dateEnregistrement']
          : DateTime.parse(
              json['dateEnregistrement'] ?? DateTime.now().toIso8601String()),
    );
  }
}
