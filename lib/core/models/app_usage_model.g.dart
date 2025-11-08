// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_usage_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppUsageDataAdapter extends TypeAdapter<AppUsageData> {
  @override
  final int typeId = 0;

  @override
  AppUsageData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppUsageData(
      appName: fields[0] as String,
      packageName: fields[1] as String,
      durationInSeconds: fields[2] as int,
      timestamp: fields[3] as DateTime,
      appIcon: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, AppUsageData obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.appName)
      ..writeByte(1)
      ..write(obj.packageName)
      ..writeByte(2)
      ..write(obj.durationInSeconds)
      ..writeByte(3)
      ..write(obj.timestamp)
      ..writeByte(4)
      ..write(obj.appIcon);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUsageDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
