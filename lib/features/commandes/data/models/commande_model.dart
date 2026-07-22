import 'package:hive/hive.dart';
import '../../../commandes/domain/entities/commande.dart';

part 'commande_model.g.dart';

@HiveType(typeId: 1)
class CommandeModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String couturierId;

  @HiveField(2)
  final String clientId;

  @HiveField(3)
  final String clientNom;

  @HiveField(4)
  final DateTime date;

  @HiveField(5)
  final String typeCouture;

  @HiveField(6)
  final String tissu;

  @HiveField(7)
  final int prix;

  @HiveField(8)
  final String statut;

  @HiveField(9)
  final DateTime? dateLivraisonPrevue;

  @HiveField(10)
  final String? description;

  // Champs ajoutés pour la gestion intelligente des mesures.
  // Nullables afin de rester compatibles avec les commandes
  // enregistrées avant leur introduction.
  @HiveField(11)
  final String? genre;

  @HiveField(12)
  final String? categorie;

  @HiveField(13)
  final String? couleur;

  @HiveField(14)
  final int? quantite;

  @HiveField(15)
  final int? avance;

  @HiveField(16)
  final String? photoPath;

  CommandeModel({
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
    this.genre,
    this.categorie,
    this.couleur,
    this.quantite,
    this.avance,
    this.photoPath,
  });

  factory CommandeModel.fromJson(Map<String, dynamic> json) {
    return CommandeModel(
      id: json['id'] ?? '',
      couturierId: json['couturierId'] ?? '',
      clientId: json['clientId'] ?? '',
      clientNom: json['clientNom'] ?? '',
      date: json['date'] is DateTime
          ? json['date']
          : DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      typeCouture: json['typeCouture'] ?? '',
      tissu: json['tissu'] ?? '',
      prix: json['prix'] ?? 0,
      statut: json['statut'] ?? 'enregistree',
      dateLivraisonPrevue: json['dateLivraisonPrevue'] != null
          ? (json['dateLivraisonPrevue'] is DateTime
              ? json['dateLivraisonPrevue']
              : DateTime.parse(json['dateLivraisonPrevue']))
          : null,
      description: json['description'],
      genre: json['genre'],
      categorie: json['categorie'],
      couleur: json['couleur'],
      quantite: json['quantite'],
      avance: json['avance'],
      photoPath: json['photoPath'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'couturierId': couturierId,
        'clientId': clientId,
        'clientNom': clientNom,
        'date': date.toIso8601String(),
        'typeCouture': typeCouture,
        'tissu': tissu,
        'prix': prix,
        'statut': statut,
        'dateLivraisonPrevue': dateLivraisonPrevue?.toIso8601String(),
        'description': description,
        'genre': genre,
        'categorie': categorie,
        'couleur': couleur,
        'quantite': quantite,
        'avance': avance,
        'photoPath': photoPath,
      };

  Commande toDomain() => Commande(
        id: id,
        couturierId: couturierId,
        clientId: clientId,
        clientNom: clientNom,
        date: date,
        typeCouture: typeCouture,
        tissu: tissu,
        prix: prix,
        statut: CommandeStatut.values.firstWhere((e) => e.name == statut,
            orElse: () => CommandeStatut.enregistree),
        dateLivraisonPrevue: dateLivraisonPrevue,
        description: description,
        genre: genre ?? '',
        categorie: categorie ?? '',
        couleur: couleur ?? '',
        quantite: quantite ?? 1,
        avance: avance ?? 0,
        photoPath: photoPath,
      );

  factory CommandeModel.fromDomain(Commande commande) => CommandeModel(
        id: commande.id,
        couturierId: commande.couturierId,
        clientId: commande.clientId,
        clientNom: commande.clientNom,
        date: commande.date,
        typeCouture: commande.typeCouture,
        tissu: commande.tissu,
        prix: commande.prix,
        statut: commande.statut.name,
        dateLivraisonPrevue: commande.dateLivraisonPrevue,
        description: commande.description,
        genre: commande.genre,
        categorie: commande.categorie,
        couleur: commande.couleur,
        quantite: commande.quantite,
        avance: commande.avance,
        photoPath: commande.photoPath,
      );
}
