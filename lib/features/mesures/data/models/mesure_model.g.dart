part of 'mesure_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MesureModelAdapter extends TypeAdapter<MesureModel> {
  @override
  final int typeId = 3;

  @override
  MesureModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MesureModel(
      id: fields[0] as String,
      couturierId: fields[1] as String,
      taille: fields[2] as String?,
      tourPoitrine: fields[3] as double?,
      tourTaille: fields[4] as double?,
      tourHanche: fields[5] as double?,
      longueurVetement: fields[6] as double?,
      epaule: fields[7] as double?,
      bras: fields[8] as double?,
      commentaire: fields[9] as String?,
      commandeId: fields[10] as String,
      clientNom: fields[11] as String,
      dateEnregistrement: fields[12] is String
          ? DateTime.parse(fields[12] as String)
          : fields[12] as DateTime,
      clientId: fields[13] as String? ?? '',
      commandeLabel: fields[14] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, MesureModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.couturierId)
      ..writeByte(2)
      ..write(obj.taille)
      ..writeByte(3)
      ..write(obj.tourPoitrine)
      ..writeByte(4)
      ..write(obj.tourTaille)
      ..writeByte(5)
      ..write(obj.tourHanche)
      ..writeByte(6)
      ..write(obj.longueurVetement)
      ..writeByte(7)
      ..write(obj.epaule)
      ..writeByte(8)
      ..write(obj.bras)
      ..writeByte(9)
      ..write(obj.commentaire)
      ..writeByte(10)
      ..write(obj.commandeId)
      ..writeByte(11)
      ..write(obj.clientNom)
      ..writeByte(12)
      ..write(obj.dateEnregistrement)
      ..writeByte(13)
      ..write(obj.clientId)
      ..writeByte(14)
      ..write(obj.commandeLabel);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MesureModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
