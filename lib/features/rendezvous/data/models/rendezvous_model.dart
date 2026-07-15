import 'package:hive/hive.dart';

import '../../domain/entities/rendezvous.dart';

part 'rendezvous_model.g.dart';

@HiveType(typeId: 5)
class RendezVousModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String couturierId;

  @HiveField(2)
  final String clientId;

  @HiveField(3)
  final String clientNom;

  @HiveField(4)
  final DateTime dateHeure;

  @HiveField(5)
  final String description;

  @HiveField(6)
  final String statut;

  @HiveField(7)
  final String? notes;

  @HiveField(8)
  final DateTime dateEnregistrement;

  @HiveField(9)
  final List<int> reminderDaysBefore;

  @HiveField(10)
  final int? reminderHour;

  @HiveField(11)
  final int? reminderMinute;

  RendezVousModel({
    required this.id,
    required this.couturierId,
    required this.clientId,
    required this.clientNom,
    required this.dateHeure,
    required this.description,
    required this.statut,
    required this.dateEnregistrement,
    this.notes,
    this.reminderDaysBefore = const <int>[],
    this.reminderHour,
    this.reminderMinute,
  });

  factory RendezVousModel.fromEntity(RendezVous rendezvous) {
    return RendezVousModel(
      id: rendezvous.id,
      couturierId: rendezvous.couturierId,
      clientId: rendezvous.clientId,
      clientNom: rendezvous.clientNom,
      dateHeure: rendezvous.dateHeure,
      description: rendezvous.description,
      statut: rendezvous.statut,
      notes: rendezvous.notes,
      dateEnregistrement: rendezvous.dateEnregistrement,
      reminderDaysBefore: rendezvous.reminderDaysBefore,
      reminderHour: rendezvous.reminderHour,
      reminderMinute: rendezvous.reminderMinute,
    );
  }

  RendezVous toEntity() {
    return RendezVous(
      id: id,
      couturierId: couturierId,
      clientId: clientId,
      clientNom: clientNom,
      dateHeure: dateHeure,
      description: description,
      statut: statut,
      notes: notes,
      dateEnregistrement: dateEnregistrement,
      reminderDaysBefore: reminderDaysBefore,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
    );
  }
}
