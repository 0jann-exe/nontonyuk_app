import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/tv_show_model.dart';
import '../models/watchlist_entry_model.dart';

class WatchlistFirestoreDataSource {
  WatchlistFirestoreDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('watchlist');

  Stream<List<WatchlistEntryModel>> watchEntries(String uid) {
    return watchEntrySnapshots(uid).map((snapshot) => snapshot.entries);
  }

  Stream<WatchlistRemoteSnapshot> watchEntrySnapshots(String uid) {
    return _collection(uid)
        .orderBy('savedAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => WatchlistRemoteSnapshot(
            entries: snapshot.docs
                .map(
                  (document) =>
                      WatchlistEntryModel.fromDocument(document, uid: uid),
                )
                .toList(),
            isFromCache: snapshot.metadata.isFromCache,
          ),
        );
  }

  Future<WatchlistEntryModel?> getEntry(String uid, int showId) async {
    final document = await _collection(uid).doc('$showId').get();
    if (!document.exists) return null;
    return WatchlistEntryModel.fromDocument(document, uid: uid);
  }

  Future<void> saveShow(
    String uid,
    TvShowModel show, {
    required String note,
  }) async {
    final reference = _collection(uid).doc('${show.id}');
    final existing = await reference.get();

    await reference.set({
      'show': show.toMap(),
      'note': note.trim(),
      if (!existing.exists) 'savedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateNote(String uid, int showId, String note) {
    return _collection(uid).doc('$showId').update({
      'note': note.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteEntry(String uid, int showId) {
    return _collection(uid).doc('$showId').delete();
  }
}

class WatchlistRemoteSnapshot {
  const WatchlistRemoteSnapshot({
    required this.entries,
    required this.isFromCache,
  });

  final List<WatchlistEntryModel> entries;
  final bool isFromCache;
}
