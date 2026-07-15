part of 'rendezvous_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RendezVousModelAdapter extends TypeAdapter<RendezVousModel> {
  @override
  final int typeId = 5;

  @override
  RendezVousModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RendezVousModel(
      id: fields[0] as String,
      couturierId: fields[1] as String,
      clientId: fields[2] as String,
      clientNom: fields[3] as String,
      dateHeure: fields[4] is String
          ? DateTime.parse(fields[4] as String)
          : fields[4] as DateTime,
      description: fields[5] as String,
      statut: fields[6] as String,
      notes: fields[7] as String?,
      dateEnregistrement: fields[8] is String
          ? DateTime.parse(fields[8] as String)
          : fields[8] as DateTime,
      reminderDaysBefore: (fields[9] as List?)?.cast<int>() ?? const <int>[],
      reminderHour: fields[10] as int?,
      reminderMinute: fields[11] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, RendezVousModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.couturierId)
      ..writeByte(2)
      ..write(obj.clientId)
      ..writeByte(3)
      ..write(obj.clientNom)
      ..writeByte(4)
      ..write(obj.dateHeure)
      ..writeByte(5)
      ..write(obj.description)
      ..writeByte(6)
      ..write(obj.statut)
      ..writeByte(7)
      ..write(obj.notes)
      ..writeByte(8)
      ..write(obj.dateEnregistrement)
      ..writeByte(9)
      ..write(obj.reminderDaysBefore)
      ..writeByte(10)
      ..write(obj.reminderHour)
      ..writeByte(11)
      ..write(obj.reminderMinute);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RendezVousModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
