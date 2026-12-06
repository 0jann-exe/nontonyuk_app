import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_ce/hive.dart';

import 'tv_show_model.dart';

part 'watchlist_entry_model.g.dart';

@HiveType(typeId: 2)
class WatchlistEntryModel {
  const WatchlistEntryModel({
    required this.show,
    required this.note,
    required this.savedAt,
    this.uid = '',
    this.isSynced = false,
    this.isDeleted = false,
  });

  @HiveField(0)
  final TvShowModel show;
  @HiveField(1)
  final String note;
  @HiveField(2)
  final DateTime? savedAt;
  @HiveField(3)
  final String uid;
  @HiveField(4)
  final bool isSynced;
  @HiveField(5)
  final bool isDeleted;

  WatchlistEntryModel copyWith({
    TvShowModel? show,
    String? note,
    DateTime? savedAt,
    String? uid,
    bool? isSynced,
    bool? isDeleted,
  }) {
    return WatchlistEntryModel(
      show: show ?? this.show,
      note: note ?? this.note,
      savedAt: savedAt ?? this.savedAt,
      uid: uid ?? this.uid,
      isSynced: isSynced ?? this.isSynced,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  factory WatchlistEntryModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document, {
    required String uid,
  }) {
    final data = document.data() ?? <String, dynamic>{};
    final rawShow = data['show'];
    final savedAtValue = data['savedAt'];

    return WatchlistEntryModel(
      show: rawShow is Map
          ? TvShowModel.fromMap(Map<String, dynamic>.from(rawShow))
          : TvShowModel.fromMap(data),
      note: data['note'] as String? ?? '',
      savedAt: savedAtValue is Timestamp ? savedAtValue.toDate() : null,
      uid: uid,
      isSynced: true,
    );
  }
}
