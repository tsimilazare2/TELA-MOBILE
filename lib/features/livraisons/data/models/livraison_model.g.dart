// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'livraison_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LivraisonModelAdapter extends TypeAdapter<LivraisonModel> {
  @override
  final int typeId = 2;

  @override
  LivraisonModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LivraisonModel(
      id: fields[0] as String,
      couturierId: fields[1] as String,
      commandeId: fields[2] as String,
      clientNom: fields[3] as String,
      dateLivraison: fields[4] is String
          ? DateTime.parse(fields[4] as String)
          : fields[4] as DateTime,
      statut: fields[5] as String,
      notes: fields[6] as String?,
      dateEnregistrement: fields[7] is String
          ? DateTime.parse(fields[7] as String)
          : fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, LivraisonModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.couturierId)
      ..writeByte(2)
      ..write(obj.commandeId)
      ..writeByte(3)
      ..write(obj.clientNom)
      ..writeByte(4)
      ..write(obj.dateLivraison)
      ..writeByte(5)
      ..write(obj.statut)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.dateEnregistrement);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LivraisonModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
