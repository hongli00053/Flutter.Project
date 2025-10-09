// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dealership.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DealershipAdapter extends TypeAdapter<Dealership> {
  @override
  final int typeId = 2;

  @override
  Dealership read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Dealership(
      id: fields[0] as int?,
      streetName: fields[1] as String,
      streetAddress: fields[2] as String,
      city: fields[3] as String,
      postalCode: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Dealership obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.streetName)
      ..writeByte(2)
      ..write(obj.streetAddress)
      ..writeByte(3)
      ..write(obj.city)
      ..writeByte(4)
      ..write(obj.postalCode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DealershipAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
