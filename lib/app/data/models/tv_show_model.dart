import 'package:hive_ce/hive.dart';

part 'tv_show_model.g.dart';

@HiveType(typeId: 1)
class TvShowModel {
  const TvShowModel({
    required this.id,
    required this.name,
    required this.summary,
    required this.imageUrl,
    required this.genres,
    required this.rating,
    required this.premiered,
    required this.status,
    required this.scheduleTime,
    required this.scheduleDays,
  });

  @HiveField(0)
  final int id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String summary;
  @HiveField(3)
  final String imageUrl;
  @HiveField(4)
  final List<String> genres;
  @HiveField(5)
  final double rating;
  @HiveField(6)
  final String premiered;
  @HiveField(7)
  final String status;
  @HiveField(8)
  final String scheduleTime;
  @HiveField(9)
  final List<String> scheduleDays;

  String get releaseYear =>
      premiered.length >= 4 ? premiered.substring(0, 4) : '';

  factory TvShowModel.fromJson(Map<String, dynamic> json) {
    final image = json['image'];
    final rating = json['rating'];
    final schedule = json['schedule'];
    final rawGenres = json['genres'];
    final rawDays = schedule is Map ? schedule['days'] : null;

    return TvShowModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      summary: _plainText(json['summary'] as String? ?? ''),
      imageUrl: image is Map
          ? image['medium'] as String? ?? image['original'] as String? ?? ''
          : '',
      genres: rawGenres is List ? rawGenres.whereType<String>().toList() : [],
      rating: rating is Map ? (rating['average'] as num?)?.toDouble() ?? 0 : 0,
      premiered: json['premiered'] as String? ?? '',
      status: json['status'] as String? ?? '',
      scheduleTime: schedule is Map ? schedule['time'] as String? ?? '' : '',
      scheduleDays: rawDays is List ? rawDays.whereType<String>().toList() : [],
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'summary': summary,
    'imageUrl': imageUrl,
    'genres': genres,
    'rating': rating,
    'premiered': premiered,
    'status': status,
    'scheduleTime': scheduleTime,
    'scheduleDays': scheduleDays,
  };

  factory TvShowModel.fromMap(Map<String, dynamic> map) =>
      TvShowModel.fromJson({
        ...map,
        'image': {'medium': map['imageUrl'] ?? ''},
        'schedule': {
          'time': map['scheduleTime'] ?? '',
          'days': map['scheduleDays'] ?? const <String>[],
        },
        'rating': {'average': map['rating']},
      });

  static String _plainText(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&#039;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
