/// Valeur d'une mesure enregistrée pour une commande.
///
/// Les mesures ne sont plus stockées directement dans la commande :
/// chaque valeur est une entité séparée reliant une commande à une
/// définition de mesure.
///
/// Exemple : commandeId=18, mesureId=tour_poitrine, valeur=98 (cm)
class CommandeMesure {
  final String id;
  final String commandeId;
  final String mesureId;
  final double valeur;

  const CommandeMesure({
    required this.id,
    required this.commandeId,
    required this.mesureId,
    required this.valeur,
  });

  CommandeMesure copyWith({
    String? id,
    String? commandeId,
    String? mesureId,
    double? valeur,
  }) {
    return CommandeMesure(
      id: id ?? this.id,
      commandeId: commandeId ?? this.commandeId,
      mesureId: mesureId ?? this.mesureId,
      valeur: valeur ?? this.valeur,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'commandeId': commandeId,
        'mesureId': mesureId,
        'valeur': valeur,
      };

  factory CommandeMesure.fromJson(Map<String, dynamic> json) {
    return CommandeMesure(
      id: json['id'] ?? '',
      commandeId: json['commandeId'] ?? '',
      mesureId: json['mesureId'] ?? '',
      valeur: json['valeur'] is num ? (json['valeur'] as num).toDouble() : 0,
    );
  }
}
