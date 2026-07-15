class RendezVous {
  final String id;
  final String couturierId;
  final String clientId;
  final String clientNom;
  final DateTime dateHeure;
  final String description;
  final String statut;
  final String? notes;
  final List<int> reminderDaysBefore;
  final int? reminderHour;
  final int? reminderMinute;
  final DateTime dateEnregistrement;

  RendezVous({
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

  RendezVous copyWith({
    String? id,
    String? couturierId,
    String? clientId,
    String? clientNom,
    DateTime? dateHeure,
    String? description,
    String? statut,
    String? notes,
    List<int>? reminderDaysBefore,
    int? reminderHour,
    int? reminderMinute,
    DateTime? dateEnregistrement,
  }) {
    return RendezVous(
      id: id ?? this.id,
      couturierId: couturierId ?? this.couturierId,
      clientId: clientId ?? this.clientId,
      clientNom: clientNom ?? this.clientNom,
      dateHeure: dateHeure ?? this.dateHeure,
      description: description ?? this.description,
      statut: statut ?? this.statut,
      dateEnregistrement: dateEnregistrement ?? this.dateEnregistrement,
      notes: notes ?? this.notes,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'couturierId': couturierId,
        'clientId': clientId,
        'clientNom': clientNom,
        'dateHeure': dateHeure.toIso8601String(),
        'description': description,
        'statut': statut,
        'notes': notes,
        'reminderDaysBefore': reminderDaysBefore,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'dateEnregistrement': dateEnregistrement.toIso8601String(),
      };

  factory RendezVous.fromJson(Map<String, dynamic> json) {
    return RendezVous(
      id: json['id'] ?? '',
      couturierId: json['couturierId'] ?? '',
      clientId: json['clientId'] ?? '',
      clientNom: json['clientNom'] ?? '',
      dateHeure: json['dateHeure'] is DateTime
          ? json['dateHeure']
          : DateTime.parse(
              json['dateHeure'] ?? DateTime.now().toIso8601String(),
            ),
      description: json['description'] ?? '',
      statut: json['statut'] ?? 'planifie',
      notes: json['notes'],
      reminderDaysBefore: (json['reminderDaysBefore'] as List?)
              ?.map((value) => value as int)
              .toList() ??
          const <int>[],
      reminderHour: json['reminderHour'] as int?,
      reminderMinute: json['reminderMinute'] as int?,
      dateEnregistrement: json['dateEnregistrement'] is DateTime
          ? json['dateEnregistrement']
          : DateTime.parse(
              json['dateEnregistrement'] ?? DateTime.now().toIso8601String(),
            ),
    );
  }
}
