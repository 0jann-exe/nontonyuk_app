import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/nonton_bottom_navigation.dart';
import '../../../data/models/tv_episode_model.dart';
import '../../../data/models/tv_show_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/detail_controller.dart';

class DetailView extends GetView<DetailController> {
  const DetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Detail Serial TV',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final show = controller.show.value;
          if (show == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  controller.errorMessage.value.isEmpty
                      ? 'Detail serial tidak tersedia.'
                      : controller.errorMessage.value,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: SizedBox(
                        width: 168,
                        height: 228,
                        child: show.imageUrl.isEmpty
                            ? _posterFallback(isDark)
                            : Image.network(
                                show.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    _posterFallback(isDark),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 17),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          show.name,
                          style: TextStyle(
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF171717),
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _ratingBadge(show.rating, isDark),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _schedulePanel(show, isDark),
                  if (show.genres.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: show.genres
                          .map((genre) => _genreBadge(genre, isDark))
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 19),
                  _sectionLabel('SINOPSIS', isDark),
                  const SizedBox(height: 7),
                  Text(
                    show.summary.isEmpty
                        ? 'Sinopsis belum tersedia untuk serial ini.'
                        : show.summary,
                    style: TextStyle(
                      color: isDark ? Colors.white70 : const Color(0xFF454545),
                      fontSize: 13,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildNotePanel(isDark),
                  const SizedBox(height: 20),
                  _buildEpisodes(controller.episodes, isDark),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 46,
                    child: Obx(
                      () => ElevatedButton.icon(
                        onPressed: controller.isSaving.value
                            ? null
                            : controller.saveToWatchlist,
                        icon: controller.isSaving.value
                            ? const SizedBox(
                                width: 17,
                                height: 17,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                controller.isSaved.value
                                    ? Icons.check_rounded
                                    : Icons.add_rounded,
                                size: 19,
                              ),
                        label: Text(
                          controller.isSaving.value
                              ? 'Menyimpan...'
                              : controller.isSaved.value
                              ? 'Update Catatan & Simpan'
                              : 'Simpan ke Watchlist & Tambah Catatan',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark
                              ? Colors.white
                              : const Color(0xFF111111),
                          foregroundColor: isDark ? Colors.black : Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (controller.errorMessage.value.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      controller.errorMessage.value,
                      style: const TextStyle(
                        color: Color(0xFFB3261E),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
      bottomNavigationBar: NontonBottomNavigation(
        selectedIndex: -1,
        isDark: isDark,
        onSelected: (index) {
          if (index == 0) Get.offAllNamed(Routes.HOME);
          if (index == 1) Get.toNamed(Routes.SAVED);
          if (index == 2) Get.toNamed(Routes.PROFILE);
        },
      ),
    );
  }

  Widget _buildNotePanel(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1C) : const Color(0xFFFAFAFA),
        border: Border.all(
          color: isDark ? const Color(0xFF444444) : const Color(0xFFBDBDBD),
        ),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.sticky_note_2_outlined,
                color: isDark ? Colors.white70 : const Color(0xFF333333),
                size: 17,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Catatan Watchlist',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF171717),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                controller.isSaved.value ? 'TERSIMPAN' : 'PRIBADI',
                style: TextStyle(
                  color: isDark ? Colors.white54 : const Color(0xFF777777),
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            initialValue: controller.note.value,
            onChanged: controller.updateNote,
            maxLines: 3,
            minLines: 2,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF333333),
              fontSize: 12,
              height: 1.45,
            ),
            decoration: InputDecoration(
              hintText: 'Tulis catatan atau review pribadi...',
              hintStyle: TextStyle(
                color: isDark ? Colors.white38 : const Color(0xFF999999),
                fontSize: 12,
              ),
              filled: true,
              fillColor: isDark ? const Color(0xFF121212) : Colors.white,
              contentPadding: const EdgeInsets.all(10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(
                  color: isDark
                      ? const Color(0xFF444444)
                      : const Color(0xFFE0E0E0),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(
                  color: isDark
                      ? const Color(0xFF444444)
                      : const Color(0xFFE0E0E0),
                ),
              ),
            ),
          ),
          if (controller.noteError.value.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              controller.noteError.value,
              style: const TextStyle(color: Color(0xFFB3261E), fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEpisodes(List<TvEpisodeModel> episodes, bool isDark) {
    if (episodes.isEmpty) return const SizedBox.shrink();
    final latest = episodes.reversed.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('EPISODE TERBARU', isDark),
        const SizedBox(height: 8),
        for (final episode in latest)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1C1C) : const Color(0xFFFAFAFA),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF353535)
                    : const Color(0xFFE6E6E6),
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'S${episode.season} · E${episode.number}',
                  style: TextStyle(
                    color: isDark ? Colors.white60 : const Color(0xFF777777),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        episode.name,
                        style: TextStyle(
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF171717),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (episode.airdate.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          episode.airdate,
                          style: TextStyle(
                            color: isDark
                                ? Colors.white54
                                : const Color(0xFF888888),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _schedulePanel(TvShowModel show, bool isDark) {
    final schedule = [
      ...show.scheduleDays,
      if (show.scheduleTime.isNotEmpty) show.scheduleTime,
    ].join(' · ');
    final scheduleText = schedule.isEmpty ? 'Belum tersedia' : schedule;
    final premiered = show.premiered.isEmpty ? '-' : show.premiered;
    final status = show.status.isEmpty ? 'Unknown' : show.status;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1C) : const Color(0xFFFAFAFA),
        border: Border.all(
          color: isDark ? const Color(0xFF353535) : const Color(0xFFE6E6E6),
        ),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        children: [
          Expanded(
            child: _metadataColumn('JADWAL TAYANG', scheduleText, isDark),
          ),
          Expanded(child: _metadataColumn('PREMIER', premiered, isDark)),
          Expanded(child: _metadataColumn('STATUS', status, isDark)),
        ],
      ),
    );
  }

  Widget _metadataColumn(String label, String value, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white54 : const Color(0xFF888888),
            fontSize: 8,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF171717),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _ratingBadge(double rating, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF222222) : const Color(0xFFF2F6FF),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFF4385F5), size: 14),
          const SizedBox(width: 3),
          Text(
            rating > 0 ? rating.toStringAsFixed(1) : '—',
            style: const TextStyle(
              color: Color(0xFF4385F5),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _genreBadge(String genre, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF202020) : const Color(0xFFF6F6F6),
        border: Border.all(
          color: isDark ? const Color(0xFF383838) : const Color(0xFFE7E7E7),
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        genre == 'Science-Fiction' ? 'Sci-Fi' : genre,
        style: TextStyle(
          color: isDark ? Colors.white70 : const Color(0xFF555555),
          fontSize: 10,
        ),
      ),
    );
  }

  Widget _sectionLabel(String label, bool isDark) => Text(
    label,
    style: TextStyle(
      color: isDark ? Colors.white54 : const Color(0xFF777777),
      fontSize: 9,
      fontWeight: FontWeight.w700,
      letterSpacing: 1,
    ),
  );

  Widget _posterFallback(bool isDark) => Container(
    color: isDark ? const Color(0xFF242424) : const Color(0xFFEDEDED),
    alignment: Alignment.center,
    child: Icon(
      Icons.movie_outlined,
      size: 42,
      color: isDark ? Colors.white38 : const Color(0xFFAAAAAA),
    ),
  );
}
