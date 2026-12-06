import 'dart:async';

import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/tv_show_model.dart';
import '../models/watchlist_entry_model.dart';

class HiveService extends GetxService {
  static HiveService get to => Get.find<HiveService>();

  static const String _settingsBoxName = 'settings';
  static const String _showsBoxName = 'tv_shows';
  static const String _watchlistBoxName = 'watchlist';
  static const String _isDarkModeKey = 'isDarkMode';

  late final Box<dynamic> _settingsBox;
  late final Box<TvShowModel> _showsBox;
  late final Box<WatchlistEntryModel> _watchlistBox;
  late final SharedPreferences _preferences;
  final RxBool isDarkMode = false.obs;

  Future<HiveService> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TvShowModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(WatchlistEntryModelAdapter());
    }
    _settingsBox = await Hive.openBox<dynamic>(_settingsBoxName);
    _showsBox = await Hive.openBox<TvShowModel>(_showsBoxName);
    _watchlistBox = await Hive.openBox<WatchlistEntryModel>(_watchlistBoxName);
    _preferences = await SharedPreferences.getInstance();

    final oldSavedValue = _settingsBox.get(_isDarkModeKey);
    final savedValue = _preferences.getBool(_isDarkModeKey);
    isDarkMode.value = savedValue ?? (oldSavedValue is bool && oldSavedValue);
    if (savedValue == null && oldSavedValue is bool) {
      await _preferences.setBool(_isDarkModeKey, oldSavedValue);
    }

    return this;
  }

  Future<void> setDarkMode(bool enabled) async {
    await _preferences.setBool(_isDarkModeKey, enabled);
    isDarkMode.value = enabled;
  }

  Future<void> toggleTheme() => setDarkMode(!isDarkMode.value);

  Future<void> cacheShows(Iterable<TvShowModel> shows) async {
    final validShows = shows.where((show) => show.id > 0);
    await _showsBox.putAll({for (final show in validShows) show.id: show});
  }

  List<TvShowModel> getCachedShows() =>
      _showsBox.values.toList(growable: false);

  Future<void> cacheWatchlistEntry(WatchlistEntryModel entry) {
    return _watchlistBox.put(_watchlistKey(entry.uid, entry.show.id), entry);
  }

  WatchlistEntryModel? getCachedWatchlistEntry(String uid, int showId) =>
      _watchlistBox.get(_watchlistKey(uid, showId));

  List<WatchlistEntryModel> getCachedWatchlistEntries(String uid) {
    final entries = _watchlistBox.values
        .where((entry) => entry.uid == uid && !entry.isDeleted)
        .toList();
    entries.sort(
      (left, right) => (right.savedAt ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(left.savedAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
    );
    return entries;
  }

  List<WatchlistEntryModel> getPendingWatchlistEntries(String uid) =>
      _watchlistBox.values
          .where((entry) => entry.uid == uid && !entry.isSynced)
          .toList(growable: false);

  Stream<List<WatchlistEntryModel>> watchCachedWatchlistEntries(String uid) {
    return Stream.multi((controller) {
      controller.add(getCachedWatchlistEntries(uid));
      final subscription = _watchlistBox.watch().listen(
        (_) => controller.add(getCachedWatchlistEntries(uid)),
        onError: controller.addError,
      );
      controller.onCancel = subscription.cancel;
    });
  }

  Future<void> mergeRemoteWatchlistEntries(
    String uid,
    List<WatchlistEntryModel> remoteEntries, {
    required bool authoritative,
  }) async {
    final remoteIds = remoteEntries.map((entry) => entry.show.id).toSet();
    for (final remoteEntry in remoteEntries) {
      final key = _watchlistKey(uid, remoteEntry.show.id);
      final localEntry = _watchlistBox.get(key);
      if (localEntry != null &&
          (!localEntry.isSynced || localEntry.isDeleted)) {
        continue;
      }
      await _watchlistBox.put(
        key,
        remoteEntry.copyWith(uid: uid, isSynced: true, isDeleted: false),
      );
    }

    if (!authoritative) return;
    final staleKeys = <dynamic>[];
    for (final key in _watchlistBox.keys) {
      final entry = _watchlistBox.get(key);
      if (entry == null ||
          entry.uid != uid ||
          remoteIds.contains(entry.show.id)) {
        continue;
      }
      if (entry.isSynced || entry.isDeleted) staleKeys.add(key);
    }
    if (staleKeys.isNotEmpty) {
      await _watchlistBox.deleteAll(staleKeys);
    }
  }

  Future<void> markWatchlistEntrySynced(String uid, int showId) async {
    final key = _watchlistKey(uid, showId);
    final entry = _watchlistBox.get(key);
    if (entry == null) return;
    if (entry.isDeleted) {
      await _watchlistBox.delete(key);
      return;
    }
    await _watchlistBox.put(key, entry.copyWith(isSynced: true));
  }

  Future<void> markWatchlistEntryDeleted(String uid, int showId) async {
    final key = _watchlistKey(uid, showId);
    final entry = _watchlistBox.get(key);
    if (entry == null) return;
    await _watchlistBox.put(
      key,
      entry.copyWith(isSynced: false, isDeleted: true),
    );
  }

  Future<void> removeCachedWatchlistEntry(String uid, int showId) {
    return _watchlistBox.delete(_watchlistKey(uid, showId));
  }

  String _watchlistKey(String uid, int showId) => '$uid:$showId';
}
