import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:nontonyuk_app/app/data/models/tv_show_model.dart';
import 'package:nontonyuk_app/app/data/models/watchlist_entry_model.dart';

void main() {
  test('TVMaze show data round-trips through the local cache model', () {
    final show = TvShowModel.fromJson({
      'id': 42,
      'name': 'Sample Show',
      'summary': '<p>A <b>sample</b> story.</p>',
      'image': {'medium': 'https://example.test/poster.jpg'},
      'genres': ['Drama', 'Mystery'],
      'rating': {'average': 8.4},
      'premiered': '2024-01-02',
      'status': 'Running',
      'schedule': {
        'time': '20:00',
        'days': ['Monday'],
      },
    });

    final cached = TvShowModel.fromMap(show.toMap());

    expect(cached.id, 42);
    expect(cached.summary, 'A sample story.');
    expect(cached.genres, ['Drama', 'Mystery']);
    expect(cached.rating, 8.4);
    expect(cached.scheduleDays, ['Monday']);
  });

  test('Hive adapters persist watchlist entries for offline use', () async {
    final directory = await Directory.systemTemp.createTemp('nontonyuk_hive_');
    try {
      Hive.init(directory.path);
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(TvShowModelAdapter());
      }
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(WatchlistEntryModelAdapter());
      }

      final box = await Hive.openBox<WatchlistEntryModel>('watchlist_test');
      const entry = WatchlistEntryModel(
        show: TvShowModel(
          id: 42,
          name: 'Sample Show',
          summary: 'A sample story.',
          imageUrl: 'https://example.test/poster.jpg',
          genres: ['Drama'],
          rating: 8.4,
          premiered: '2024-01-02',
          status: 'Running',
          scheduleTime: '20:00',
          scheduleDays: ['Monday'],
        ),
        note: 'Watch next week',
        savedAt: null,
        uid: 'user-42',
        isSynced: false,
      );
      await box.put('user-42:42', entry);

      final restored = box.get('user-42:42');
      expect(restored?.show.name, 'Sample Show');
      expect(restored?.note, 'Watch next week');
      expect(restored?.uid, 'user-42');
      expect(restored?.isSynced, isFalse);

      await box.close();
    } finally {
      await Hive.close();
      await directory.delete(recursive: true);
    }
  });
}
