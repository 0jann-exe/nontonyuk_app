import '../../core/network/dio_client.dart';
import '../local/hive_service.dart';
import '../models/tv_episode_model.dart';
import '../models/tv_show_model.dart';
import '../remote/tv_show_remote_data_source.dart';

abstract class TvShowRepository {
  List<TvShowModel> getCachedShows();
  Future<List<TvShowModel>> fetchShows({int page = 0});
  Future<List<TvShowModel>> searchShows(String query);
  Future<TvShowModel> fetchShowDetails(int id);
  Future<List<TvEpisodeModel>> fetchEpisodes(int id);
}

class TvShowRepositoryImpl implements TvShowRepository {
  const TvShowRepositoryImpl(this._remoteDataSource, this._localStorage);

  final TvShowRemoteDataSource _remoteDataSource;
  final HiveService _localStorage;

  @override
  List<TvShowModel> getCachedShows() => _localStorage.getCachedShows();

  @override
  Future<List<TvShowModel>> fetchShows({int page = 0}) async {
    try {
      final shows = await _remoteDataSource.fetchShows(page: page);
      if (page == 0 && shows.isNotEmpty) {
        await _localStorage.cacheShows(shows);
      }
      return shows;
    } on TvMazeApiException {
      if (page == 0) {
        final cachedShows = _localStorage.getCachedShows();
        if (cachedShows.isNotEmpty) return cachedShows;
      }
      rethrow;
    }
  }

  @override
  Future<List<TvShowModel>> searchShows(String query) async {
    try {
      return await _remoteDataSource.searchShows(query);
    } on TvMazeApiException {
      final cachedShows = _localStorage.getCachedShows();
      if (cachedShows.isNotEmpty) {
        final normalizedQuery = query.trim().toLowerCase();
        return cachedShows
            .where((show) => show.name.toLowerCase().contains(normalizedQuery))
            .toList();
      }
      rethrow;
    }
  }

  @override
  Future<TvShowModel> fetchShowDetails(int id) async {
    try {
      final show = await _remoteDataSource.fetchShowDetails(id);
      await _localStorage.cacheShows([show]);
      return show;
    } on TvMazeApiException {
      for (final show in _localStorage.getCachedShows()) {
        if (show.id == id) return show;
      }
      rethrow;
    }
  }

  @override
  Future<List<TvEpisodeModel>> fetchEpisodes(int id) {
    return _remoteDataSource.fetchEpisodes(id);
  }
}
