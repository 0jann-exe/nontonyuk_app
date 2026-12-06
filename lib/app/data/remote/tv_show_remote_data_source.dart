import '../../core/network/dio_client.dart';
import '../models/tv_episode_model.dart';
import '../models/tv_show_model.dart';

abstract class TvShowRemoteDataSource {
  Future<List<TvShowModel>> fetchShows({int page = 0});
  Future<List<TvShowModel>> searchShows(String query);
  Future<TvShowModel> fetchShowDetails(int id);
  Future<List<TvEpisodeModel>> fetchEpisodes(int id);
}

class TvShowRemoteDataSourceImpl implements TvShowRemoteDataSource {
  const TvShowRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<TvShowModel>> fetchShows({int page = 0}) async {
    final response = await _dioClient.get(
      '/shows',
      queryParameters: {'page': page},
    );
    return _parseShows(response.data);
  }

  @override
  Future<List<TvShowModel>> searchShows(String query) async {
    final response = await _dioClient.get(
      '/search/shows',
      queryParameters: {'q': query},
    );
    final data = response.data;
    if (data is! List) {
      throw const FormatException('Format hasil pencarian TVMaze tidak valid.');
    }

    return data
        .whereType<Map>()
        .map((item) => item['show'])
        .whereType<Map>()
        .map((show) => TvShowModel.fromJson(Map<String, dynamic>.from(show)))
        .toList();
  }

  @override
  Future<TvShowModel> fetchShowDetails(int id) async {
    final response = await _dioClient.get('/shows/$id');
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Format detail serial TVMaze tidak valid.');
    }
    return TvShowModel.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<List<TvEpisodeModel>> fetchEpisodes(int id) async {
    final response = await _dioClient.get('/shows/$id/episodes');
    final data = response.data;
    if (data is! List) {
      throw const FormatException('Format daftar episode TVMaze tidak valid.');
    }

    return data
        .whereType<Map>()
        .map((item) => TvEpisodeModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  List<TvShowModel> _parseShows(dynamic data) {
    if (data is! List) {
      throw const FormatException('Format daftar serial TVMaze tidak valid.');
    }

    return data
        .whereType<Map>()
        .map((item) => TvShowModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
