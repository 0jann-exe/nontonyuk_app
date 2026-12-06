class TvEpisodeModel {
  const TvEpisodeModel({
    required this.name,
    required this.season,
    required this.number,
    required this.airdate,
    required this.summary,
  });

  final String name;
  final int season;
  final int number;
  final String airdate;
  final String summary;

  factory TvEpisodeModel.fromJson(Map<String, dynamic> json) {
    return TvEpisodeModel(
      name: json['name'] as String? ?? '',
      season: (json['season'] as num?)?.toInt() ?? 0,
      number: (json['number'] as num?)?.toInt() ?? 0,
      airdate: json['airdate'] as String? ?? '',
      summary: _plainText(json['summary'] as String? ?? ''),
    );
  }

  static String _plainText(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
