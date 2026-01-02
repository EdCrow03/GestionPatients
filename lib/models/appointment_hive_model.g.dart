// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_hive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppointmentHiveModelAdapter extends TypeAdapter<AppointmentHiveModel> {
  @override
  final int typeId = 1;

  @override
  AppointmentHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppointmentHiveModel(
      id: fields[0] as int,
      userId: fields[1] as int,
      createdBy: fields[2] as int,
      appointmentDate: fields[3] as DateTime,
      serviceDescription: fields[4] as String,
      confirmed: fields[5] as bool,
      createdAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, AppointmentHiveModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.createdBy)
      ..writeByte(3)
      ..write(obj.appointmentDate)
      ..writeByte(4)
      ..write(obj.serviceDescription)
      ..writeByte(5)
      ..write(obj.confirmed)
      ..writeByte(6)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppointmentHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

