// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SessionDataAdapter extends TypeAdapter<SessionData> {
  @override
  final int typeId = 1;

  @override
  SessionData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SessionData(
      id: fields[0] as String,
      appName: fields[1] as String,
      packageName: fields[2] as String,
      startTime: fields[3] as DateTime,
      endTime: fields[4] as DateTime?,
      userPurpose: fields[5] as String,
      allocatedTimeInSeconds: fields[6] as int,
      actualDurationInSeconds: fields[7] as int,
      status: fields[8] as SessionStatus,
      llmEvaluation: fields[9] as String?,
      wasSuccessful: fields[10] as bool,
      llmSuggestedTime: fields[11] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SessionData obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.appName)
      ..writeByte(2)
      ..write(obj.packageName)
      ..writeByte(3)
      ..write(obj.startTime)
      ..writeByte(4)
      ..write(obj.endTime)
      ..writeByte(5)
      ..write(obj.userPurpose)
      ..writeByte(6)
      ..write(obj.allocatedTimeInSeconds)
      ..writeByte(7)
      ..write(obj.actualDurationInSeconds)
      ..writeByte(8)
      ..write(obj.status)
      ..writeByte(9)
      ..write(obj.llmEvaluation)
      ..writeByte(10)
      ..write(obj.wasSuccessful)
      ..writeByte(11)
      ..write(obj.llmSuggestedTime);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SessionStatusAdapter extends TypeAdapter<SessionStatus> {
  @override
  final int typeId = 2;

  @override
  SessionStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return SessionStatus.active;
      case 1:
        return SessionStatus.completed;
      case 2:
        return SessionStatus.exceeded;
      case 3:
        return SessionStatus.cancelled;
      default:
        return SessionStatus.active;
    }
  }

  @override
  void write(BinaryWriter writer, SessionStatus obj) {
    switch (obj) {
      case SessionStatus.active:
        writer.writeByte(0);
        break;
      case SessionStatus.completed:
        writer.writeByte(1);
        break;
      case SessionStatus.exceeded:
        writer.writeByte(2);
        break;
      case SessionStatus.cancelled:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
