// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watchlist_entry_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WatchlistEntryModelAdapter extends TypeAdapter<WatchlistEntryModel> {
  @override
  final typeId = 2;

  @override
  WatchlistEntryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WatchlistEntryModel(
      show: fields[0] as TvShowModel,
      note: fields[1] as String,
      savedAt: fields[2] as DateTime?,
      uid: fields[3] == null ? '' : fields[3] as String,
      isSynced: fields[4] == null ? false : fields[4] as bool,
      isDeleted: fields[5] == null ? false : fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, WatchlistEntryModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.show)
      ..writeByte(1)
      ..write(obj.note)
      ..writeByte(2)
      ..write(obj.savedAt)
      ..writeByte(3)
      ..write(obj.uid)
      ..writeByte(4)
      ..write(obj.isSynced)
      ..writeByte(5)
      ..write(obj.isDeleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WatchlistEntryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
