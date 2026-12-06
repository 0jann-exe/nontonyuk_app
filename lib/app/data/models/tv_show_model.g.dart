// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_show_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TvShowModelAdapter extends TypeAdapter<TvShowModel> {
  @override
  final typeId = 1;

  @override
  TvShowModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TvShowModel(
      id: (fields[0] as num).toInt(),
      name: fields[1] as String,
      summary: fields[2] as String,
      imageUrl: fields[3] as String,
      genres: (fields[4] as List).cast<String>(),
      rating: (fields[5] as num).toDouble(),
      premiered: fields[6] as String,
      status: fields[7] as String,
      scheduleTime: fields[8] as String,
      scheduleDays: (fields[9] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, TvShowModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.summary)
      ..writeByte(3)
      ..write(obj.imageUrl)
      ..writeByte(4)
      ..write(obj.genres)
      ..writeByte(5)
      ..write(obj.rating)
      ..writeByte(6)
      ..write(obj.premiered)
      ..writeByte(7)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.scheduleTime)
      ..writeByte(9)
      ..write(obj.scheduleDays);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TvShowModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
