import 'package:hive/hive.dart';
import '../../domain/entities/livraison.dart';

part 'livraison_model.g.dart';

@HiveType(typeId: 4) // Choose a unique typeId
class LivraisonModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String couturierId;

  @HiveField(2)
  final String commandeId;

  @HiveField(3)
  final String clientNom;

  @HiveField(4)
  final DateTime dateLivraison;

  @HiveField(5)
  final String statut;

  @HiveField(6)
  final String? notes;

  @HiveField(7)
  final DateTime dateEnregistrement;

  LivraisonModel({
    required this.id,
    required this.couturierId,
    required this.commandeId,
    required this.clientNom,
    required this.dateLivraison,
    required this.statut,
    required this.dateEnregistrement,
    this.notes,
  });

  factory LivraisonModel.fromEntity(Livraison livraison) {
    return LivraisonModel(
      id: livraison.id,
      couturierId: livraison.couturierId,
      commandeId: livraison.commandeId,
      clientNom: livraison.clientNom,
      dateLivraison: livraison.dateLivraison,
      statut: livraison.statut,
      notes: livraison.notes,
      dateEnregistrement: livraison.dateEnregistrement,
    );
  }

  Livraison toEntity() {
    return Livraison(
      id: id,
      couturierId: couturierId,
      commandeId: commandeId,
      clientNom: clientNom,
      dateLivraison: dateLivraison,
      statut: statut,
      notes: notes,
      dateEnregistrement: dateEnregistrement,
    );
  }
}
