// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_report_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CachedReportModelAdapter extends TypeAdapter<CachedReportModel> {
  @override
  final int typeId = 0;

  @override
  CachedReportModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CachedReportModel(
      title: fields[0] as String,
      description: fields[1] as String,
      category: fields[5] as String,
      latitude: fields[2] as double,
      longitude: fields[3] as double,
      localImagePath: fields[4] as String,
      createdAt: fields[6] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, CachedReportModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.latitude)
      ..writeByte(3)
      ..write(obj.longitude)
      ..writeByte(4)
      ..write(obj.localImagePath)
      ..writeByte(5)
      ..write(obj.category)
      ..writeByte(6)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CachedReportModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
