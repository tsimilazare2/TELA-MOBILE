enum MesureField {
  taille('Taille'),
  tourPoitrine('Tour de poitrine'),
  tourTaille('Tour de taille'),
  tourHanche('Tour de hanche'),
  longueurVetement('Longueur vêtement'),
  epaule('Épaule'),
  bras('Bras');

  final String label;

  const MesureField(this.label);
}

class MesureTemplate {
  final String id;
  final String couturierId;
  final String templateName;
  final String typeCouture;
  final String tissu;
  final List<MesureField> fields;
  final String? description;
  final DateTime createdAt;

  MesureTemplate({
    required this.id,
    required this.couturierId,
    required this.templateName,
    required this.typeCouture,
    required this.tissu,
    required this.fields,
    this.description,
    required this.createdAt,
  });

  MesureTemplate copyWith({
    String? id,
    String? couturierId,
    String? templateName,
    String? typeCouture,
    String? tissu,
    List<MesureField>? fields,
    String? description,
    DateTime? createdAt,
  }) {
    return MesureTemplate(
      id: id ?? this.id,
      couturierId: couturierId ?? this.couturierId,
      templateName: templateName ?? this.templateName,
      typeCouture: typeCouture ?? this.typeCouture,
      tissu: tissu ?? this.tissu,
      fields: fields ?? this.fields,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'couturierId': couturierId,
        'templateName': templateName,
        'typeCouture': typeCouture,
        'tissu': tissu,
        'fields': fields.map((field) => field.name).toList(),
        'description': description,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MesureTemplate.fromJson(Map<String, dynamic> json) {
    final fieldNames = (json['fields'] as List<dynamic>?)
            ?.map((item) => item.toString())
            .toList() ??
        <String>[];

    final fields = fieldNames
        .map((name) => MesureField.values.firstWhere(
              (field) => field.name == name,
              orElse: () => MesureField.taille,
            ))
        .toList();

    return MesureTemplate(
      id: json['id'] ?? '',
      couturierId: json['couturierId'] ?? '',
      templateName: json['templateName'] ?? '',
      typeCouture: json['typeCouture'] ?? '',
      tissu: json['tissu'] ?? '',
      fields: fields,
      description: json['description'],
      createdAt: json['createdAt'] is DateTime
          ? json['createdAt']
          : DateTime.parse(
              json['createdAt'] ?? DateTime.now().toIso8601String(),
            ),
    );
  }
}
