import 'package:hive/hive.dart';
import '../../../clients/domain/entities/client.dart';

part 'client_model.g.dart';

@HiveType(typeId: 0)
class ClientModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String couturierId;

  @HiveField(2)
  final String nom;

  @HiveField(3)
  final String telephone;

  @HiveField(4)
  final String adresse;

  @HiveField(5)
  final DateTime dateEnregistrement;

  ClientModel({
    required this.id,
    required this.couturierId,
    required this.nom,
    required this.telephone,
    required this.adresse,
    required this.dateEnregistrement,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    return ClientModel(
      id: json['id'] ?? '',
      couturierId: json['couturierId'] ?? '',
      nom: json['nom'] ?? '',
      telephone: json['telephone'] ?? '',
      adresse: json['adresse'] ?? '',
      dateEnregistrement: json['dateEnregistrement'] is DateTime
          ? json['dateEnregistrement']
          : DateTime.parse(
              json['dateEnregistrement'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'couturierId': couturierId,
        'nom': nom,
        'telephone': telephone,
        'adresse': adresse,
        'dateEnregistrement': dateEnregistrement.toIso8601String(),
      };

  Client toDomain() => Client(
        id: id,
        couturierId: couturierId,
        nom: nom,
        telephone: telephone,
        adresse: adresse,
        dateEnregistrement: dateEnregistrement,
      );

  factory ClientModel.fromDomain(Client client) => ClientModel(
        id: client.id,
        couturierId: client.couturierId,
        nom: client.nom,
        telephone: client.telephone,
        adresse: client.adresse,
        dateEnregistrement: client.dateEnregistrement,
      );
}
