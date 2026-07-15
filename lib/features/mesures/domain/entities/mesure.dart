class Mesure {
  final String id;
  final String couturierId;
  final String clientId;
  final String commandeId;
  final String commandeLabel;
  final String clientNom;
  final String? taille;
  final double? tourPoitrine;
  final double? tourTaille;
  final double? tourHanche;
  final double? longueurVetement;
  final double? epaule;
  final double? bras;
  final String? commentaire;
  final DateTime dateEnregistrement;

  Mesure({
    required this.id,
    required this.couturierId,
    required this.clientId,
    required this.commandeId,
    required this.commandeLabel,
    required this.clientNom,
    required this.dateEnregistrement,
    this.taille,
    this.tourPoitrine,
    this.tourTaille,
    this.tourHanche,
    this.longueurVetement,
    this.epaule,
    this.bras,
    this.commentaire,
  });

  Mesure copyWith({
    String? id,
    String? couturierId,
    String? clientId,
    String? commandeId,
    String? commandeLabel,
    String? clientNom,
    String? taille,
    double? tourPoitrine,
    double? tourTaille,
    double? tourHanche,
    double? longueurVetement,
    double? epaule,
    double? bras,
    String? commentaire,
    DateTime? dateEnregistrement,
  }) {
    return Mesure(
      id: id ?? this.id,
      couturierId: couturierId ?? this.couturierId,
      clientId: clientId ?? this.clientId,
      commandeId: commandeId ?? this.commandeId,
      commandeLabel: commandeLabel ?? this.commandeLabel,
      clientNom: clientNom ?? this.clientNom,
      dateEnregistrement: dateEnregistrement ?? this.dateEnregistrement,
      taille: taille ?? this.taille,
      tourPoitrine: tourPoitrine ?? this.tourPoitrine,
      tourTaille: tourTaille ?? this.tourTaille,
      tourHanche: tourHanche ?? this.tourHanche,
      longueurVetement: longueurVetement ?? this.longueurVetement,
      epaule: epaule ?? this.epaule,
      bras: bras ?? this.bras,
      commentaire: commentaire ?? this.commentaire,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'couturierId': couturierId,
        'clientId': clientId,
        'commandeId': commandeId,
        'commandeLabel': commandeLabel,
        'clientNom': clientNom,
        'dateEnregistrement': dateEnregistrement.toIso8601String(),
        'taille': taille,
        'tourPoitrine': tourPoitrine,
        'tourTaille': tourTaille,
        'tourHanche': tourHanche,
        'longueurVetement': longueurVetement,
        'epaule': epaule,
        'bras': bras,
        'commentaire': commentaire,
      };

  factory Mesure.fromJson(Map<String, dynamic> json) {
    return Mesure(
      id: json['id'] ?? '',
      couturierId: json['couturierId'] ?? '',
      clientId: json['clientId'] ?? '',
      commandeId: json['commandeId'] ?? '',
      commandeLabel: json['commandeLabel'] ?? '',
      clientNom: json['clientNom'] ?? '',
      dateEnregistrement: json['dateEnregistrement'] is DateTime
          ? json['dateEnregistrement']
          : DateTime.parse(
              json['dateEnregistrement'] ?? DateTime.now().toIso8601String(),
            ),
      taille: json['taille'],
      tourPoitrine: json['tourPoitrine'] is num
          ? (json['tourPoitrine'] as num).toDouble()
          : null,
      tourTaille: json['tourTaille'] is num
          ? (json['tourTaille'] as num).toDouble()
          : null,
      tourHanche: json['tourHanche'] is num
          ? (json['tourHanche'] as num).toDouble()
          : null,
      longueurVetement: json['longueurVetement'] is num
          ? (json['longueurVetement'] as num).toDouble()
          : null,
      epaule: json['epaule'] is num ? (json['epaule'] as num).toDouble() : null,
      bras: json['bras'] is num ? (json['bras'] as num).toDouble() : null,
      commentaire: json['commentaire'],
    );
  }
}
