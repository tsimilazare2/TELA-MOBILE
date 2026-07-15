import 'package:hive/hive.dart';

import '../../domain/entities/mesure.dart';

part 'mesure_model.g.dart';

@HiveType(typeId: 3)
class MesureModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String couturierId;

  @HiveField(2)
  final String? taille;

  @HiveField(3)
  final double? tourPoitrine;

  @HiveField(4)
  final double? tourTaille;

  @HiveField(5)
  final double? tourHanche;

  @HiveField(6)
  final double? longueurVetement;

  @HiveField(7)
  final double? epaule;

  @HiveField(8)
  final double? bras;

  @HiveField(9)
  final String? commentaire;

  @HiveField(10)
  final String commandeId;

  @HiveField(11)
  final String clientNom;

  @HiveField(12)
  final DateTime dateEnregistrement;

  @HiveField(13)
  final String clientId;

  @HiveField(14)
  final String commandeLabel;

  MesureModel({
    required this.id,
    required this.couturierId,
    required this.commandeId,
    required this.clientNom,
    required this.dateEnregistrement,
    required this.clientId,
    required this.commandeLabel,
    this.taille,
    this.tourPoitrine,
    this.tourTaille,
    this.tourHanche,
    this.longueurVetement,
    this.epaule,
    this.bras,
    this.commentaire,
  });

  factory MesureModel.fromJson(Map<String, dynamic> json) {
    return MesureModel(
      id: json['id'] ?? '',
      couturierId: json['couturierId'] ?? '',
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
      commandeId: json['commandeId'] ?? '',
      clientNom: json['clientNom'] ?? '',
      clientId: json['clientId'] ?? '',
      commandeLabel: json['commandeLabel'] ?? '',
      dateEnregistrement: json['dateEnregistrement'] is DateTime
          ? json['dateEnregistrement']
          : DateTime.parse(
              json['dateEnregistrement'] ?? DateTime.now().toIso8601String(),
            ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'couturierId': couturierId,
        'taille': taille,
        'tourPoitrine': tourPoitrine,
        'tourTaille': tourTaille,
        'tourHanche': tourHanche,
        'longueurVetement': longueurVetement,
        'epaule': epaule,
        'bras': bras,
        'commentaire': commentaire,
        'commandeId': commandeId,
        'clientNom': clientNom,
        'clientId': clientId,
        'commandeLabel': commandeLabel,
        'dateEnregistrement': dateEnregistrement.toIso8601String(),
      };

  Mesure toDomain() => Mesure(
        id: id,
        couturierId: couturierId,
        clientId: clientId,
        taille: taille,
        tourPoitrine: tourPoitrine,
        tourTaille: tourTaille,
        tourHanche: tourHanche,
        longueurVetement: longueurVetement,
        epaule: epaule,
        bras: bras,
        commentaire: commentaire,
        commandeId: commandeId,
        commandeLabel: commandeLabel,
        clientNom: clientNom,
        dateEnregistrement: dateEnregistrement,
      );

  factory MesureModel.fromDomain(Mesure mesure) => MesureModel(
        id: mesure.id,
        couturierId: mesure.couturierId,
        taille: mesure.taille,
        tourPoitrine: mesure.tourPoitrine,
        tourTaille: mesure.tourTaille,
        tourHanche: mesure.tourHanche,
        longueurVetement: mesure.longueurVetement,
        epaule: mesure.epaule,
        bras: mesure.bras,
        commentaire: mesure.commentaire,
        commandeId: mesure.commandeId,
        commandeLabel: mesure.commandeLabel,
        clientNom: mesure.clientNom,
        clientId: mesure.clientId,
        dateEnregistrement: mesure.dateEnregistrement,
      );
}
