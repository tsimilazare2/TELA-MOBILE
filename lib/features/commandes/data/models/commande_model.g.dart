// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commande_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CommandeModelAdapter extends TypeAdapter<CommandeModel> {
  @override
  final int typeId = 1;

  @override
  CommandeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CommandeModel(
      id: fields[0] as String,
      couturierId: fields[1] as String,
      clientId: fields[2] as String,
      clientNom: fields[3] as String,
      date: fields[4] is String
          ? DateTime.parse(fields[4] as String)
          : fields[4] as DateTime,
      typeCouture: fields[5] as String,
      tissu: fields[6] as String,
      prix: fields[7] as int,
      statut: fields[8] as String,
      dateLivraisonPrevue: fields[9] is String
          ? DateTime.tryParse(fields[9] as String)
          : fields[9] as DateTime?,
      description: fields[10] as String?,
      genre: fields[11] as String?,
      categorie: fields[12] as String?,
      couleur: fields[13] as String?,
      quantite: fields[14] as int?,
      avance: fields[15] as int?,
      photoPath: fields[16] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CommandeModel obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.couturierId)
      ..writeByte(2)
      ..write(obj.clientId)
      ..writeByte(3)
      ..write(obj.clientNom)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.typeCouture)
      ..writeByte(6)
      ..write(obj.tissu)
      ..writeByte(7)
      ..write(obj.prix)
      ..writeByte(8)
      ..write(obj.statut)
      ..writeByte(9)
      ..write(obj.dateLivraisonPrevue)
      ..writeByte(10)
      ..write(obj.description)
      ..writeByte(11)
      ..write(obj.genre)
      ..writeByte(12)
      ..write(obj.categorie)
      ..writeByte(13)
      ..write(obj.couleur)
      ..writeByte(14)
      ..write(obj.quantite)
      ..writeByte(15)
      ..write(obj.avance)
      ..writeByte(16)
      ..write(obj.photoPath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommandeModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
