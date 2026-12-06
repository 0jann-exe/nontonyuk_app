import 'dart:async';

import '../local/hive_service.dart';
import '../models/tv_show_model.dart';
import '../models/watchlist_entry_model.dart';
import '../remote/watchlist_firestore_data_source.dart';

abstract class WatchlistRepository {
  Stream<List<WatchlistEntryModel>> watchEntries(String uid);
  Future<WatchlistEntryModel?> getEntry(String uid, int showId);
  Future<void> saveShow(String uid, TvShowModel show, {required String note});
  Future<void> updateNote(String uid, int showId, String note);
  Future<void> deleteEntry(String uid, int showId);
}

class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl(this._dataSource, this._localStorage);

  final WatchlistFirestoreDataSource _dataSource;
  final HiveService _localStorage;
  final Set<String> _syncingUsers = {};

  @override
  Stream<List<WatchlistEntryModel>> watchEntries(String uid) {
    return Stream.multi((controller) {
      final cachedEntries = _localStorage.getCachedWatchlistEntries(uid);
      if (cachedEntries.isNotEmpty) controller.add(cachedEntries);
      final localSubscription = _localStorage
          .watchCachedWatchlistEntries(uid)
          .listen(controller.add, onError: controller.addError);
      final remoteSubscription = _dataSource
          .watchEntrySnapshots(uid)
          .listen(
            (snapshot) {
              unawaited(
                _mergeRemoteSnapshot(uid, snapshot, controller).catchError((
                  Object error,
                  StackTrace stackTrace,
                ) {
                  controller.addError(error, stackTrace);
                }),
              );
            },
            onError: (Object error, StackTrace stackTrace) {
              controller.addError(error, stackTrace);
            },
          );
      controller.onCancel = () async {
        await localSubscription.cancel();
        await remoteSubscription.cancel();
      };
    });
  }

  @override
  Future<WatchlistEntryModel?> getEntry(String uid, int showId) async {
    final cached = _localStorage.getCachedWatchlistEntry(uid, showId);
    if (cached != null) return cached.isDeleted ? null : cached;

    final remote = await _dataSource.getEntry(uid, showId);
    if (remote != null) {
      await _localStorage.cacheWatchlistEntry(remote);
    }
    return remote;
  }

  @override
  Future<void> saveShow(
    String uid,
    TvShowModel show, {
    required String note,
  }) async {
    final previous = _localStorage.getCachedWatchlistEntry(uid, show.id);
    await _localStorage.cacheWatchlistEntry(
      WatchlistEntryModel(
        show: show,
        note: note.trim(),
        savedAt: previous?.savedAt ?? DateTime.now(),
        uid: uid,
        isSynced: false,
      ),
    );
    unawaited(_syncPendingEntries(uid));
  }

  @override
  Future<void> updateNote(String uid, int showId, String note) async {
    final entry = await getEntry(uid, showId);
    if (entry == null) {
      throw StateError('Serial tidak ditemukan di watchlist lokal atau akun.');
    }
    await _localStorage.cacheWatchlistEntry(
      entry.copyWith(note: note.trim(), isSynced: false, isDeleted: false),
    );
    unawaited(_syncPendingEntries(uid));
  }

  @override
  Future<void> deleteEntry(String uid, int showId) async {
    var entry = _localStorage.getCachedWatchlistEntry(uid, showId);
    entry ??= await _dataSource.getEntry(uid, showId);
    if (entry == null) return;

    await _localStorage.cacheWatchlistEntry(
      entry.copyWith(isSynced: false, isDeleted: true),
    );
    unawaited(_syncPendingEntries(uid));
  }

  Future<void> _syncPendingEntries(String uid) async {
    if (!_syncingUsers.add(uid)) return;
    try {
      for (final entry in _localStorage.getPendingWatchlistEntries(uid)) {
        try {
          if (entry.isDeleted) {
            await _dataSource.deleteEntry(uid, entry.show.id);
          } else {
            await _dataSource.saveShow(uid, entry.show, note: entry.note);
          }
          await _localStorage.markWatchlistEntrySynced(uid, entry.show.id);
        } catch (_) {
          // Keep the pending mutation locally; retry on the next Firestore snapshot.
        }
      }
    } finally {
      _syncingUsers.remove(uid);
    }
  }

  Future<void> _mergeRemoteSnapshot(
    String uid,
    WatchlistRemoteSnapshot snapshot,
    MultiStreamController<List<WatchlistEntryModel>> controller,
  ) async {
    await _localStorage.mergeRemoteWatchlistEntries(
      uid,
      snapshot.entries,
      authoritative: !snapshot.isFromCache,
    );
    if (!controller.isClosed) {
      controller.add(_localStorage.getCachedWatchlistEntries(uid));
    }
    await _syncPendingEntries(uid);
  }
}
