import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/services/auth_service.dart';
import '../../../data/local/hive_service.dart';
import '../../../data/models/tv_show_model.dart';
import '../../../core/widgets/nonton_bottom_navigation.dart';
import '../../../routes/app_routes.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refreshShows,
          color: Colors.black,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTopBar(isDark),
                          const SizedBox(height: 24),
                          _buildSearchField(isDark),
                          const SizedBox(height: 20),
                          _buildGenreFilters(isDark),
                          const SizedBox(height: 24),
                          _buildContent(isDark),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NontonBottomNavigation(
        selectedIndex: 0,
        isDark: isDark,
        onSelected: (index) {
          if (index == 1) Get.toNamed(Routes.SAVED);
          if (index == 2) Get.toNamed(Routes.PROFILE);
        },
      ),
    );
  }

  Widget _buildTopBar(bool isDark) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Image.asset('assets/logo/logo_app.png'),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'NONTONYUK',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF171717),
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 2),
            _buildGreeting(isDark),
          ],
        ),
        const Spacer(),
        Obx(
          () => IconButton(
            tooltip: HiveService.to.isDarkMode.value
                ? 'Ganti ke mode terang'
                : 'Ganti ke mode gelap',
            onPressed: controller.toggleTheme,
            icon: Icon(
              HiveService.to.isDarkMode.value
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              color: isDark ? Colors.white : const Color(0xFF171717),
              size: 20,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Watchlist',
          onPressed: () => Get.toNamed(Routes.SAVED),
          icon: Image.asset(
            'assets/icon/icon_wathclish.png',
            width: 21,
            height: 21,
            color: isDark ? Colors.white : const Color(0xFF171717),
          ),
        ),
        IconButton(
          tooltip: 'Profil',
          onPressed: () => Get.toNamed(Routes.PROFILE),
          icon: Image.asset(
            'assets/icon/icon_profil.png',
            width: 22,
            height: 22,
            color: isDark ? Colors.white : const Color(0xFF171717),
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting(bool isDark) {
    return Obx(() {
      final user = AuthService.to.currentUser.value;
      final name = user?.displayName?.trim().split(' ').first ?? '';
      return Text(
        'Halo, ${name.isEmpty ? 'Sobat' : name}!',
        style: TextStyle(
          color: isDark ? Colors.white60 : const Color(0xFF777777),
          fontSize: 10,
        ),
      );
    });
  }

  Widget _buildSearchField(bool isDark) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1C) : const Color(0xFFF7F7F7),
        border: Border.all(
          color: isDark ? const Color(0xFF333333) : const Color(0xFFE7E7E7),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(
            Icons.search_rounded,
            color: isDark ? Colors.white60 : const Color(0xFF777777),
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              textInputAction: TextInputAction.search,
              onChanged: controller.onSearchChanged,
              onSubmitted: controller.onSearchChanged,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF171717),
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Cari serial TV...',
                hintStyle: TextStyle(
                  color: isDark ? Colors.white54 : const Color(0xFF888888),
                  fontSize: 14,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          Obx(
            () => controller.isSearching.value
                ? const Padding(
                    padding: EdgeInsets.only(right: 14),
                    child: SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.black,
                      ),
                    ),
                  )
                : const SizedBox(width: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildGenreFilters(bool isDark) {
    return SizedBox(
      height: 36,
      child: Obx(() {
        final genres = controller.genres;
        final selectedGenre = controller.selectedGenre.value;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: genres.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final genre = genres[index];
            final selected = selectedGenre == genre;

            return GestureDetector(
              onTap: () => controller.selectGenre(genre),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(horizontal: 15),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? (isDark ? Colors.white : Colors.black)
                      : Colors.transparent,
                  border: Border.all(
                    color: selected
                        ? (isDark ? Colors.white : Colors.black)
                        : (isDark
                              ? const Color(0xFF454545)
                              : const Color(0xFFE3E3E3)),
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  genre,
                  style: TextStyle(
                    color: selected
                        ? (isDark ? Colors.black : Colors.white)
                        : (isDark ? Colors.white70 : const Color(0xFF555555)),
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildContent(bool isDark) {
    return Obx(() {
      if (controller.isLoading.value && controller.catalog.isEmpty) {
        return _buildLoadingState(isDark);
      }

      if (controller.isSearching.value &&
          controller.searchQuery.value.trim().isNotEmpty &&
          controller.shows.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 38),
          child: Center(
            child: Column(
              children: [
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Mencari serial...',
                  style: TextStyle(
                    color: isDark ? Colors.white60 : const Color(0xFF777777),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.shows.isEmpty) {
        return _buildErrorState(isDark);
      }

      final visibleShows = controller.visibleShows;
      if (visibleShows.isEmpty) return _buildEmptyState(isDark);

      final isWatchlist = controller.selectedTab.value == 1;
      final hasSearch = controller.searchQuery.value.trim().isNotEmpty;
      final featuredShow = controller.featuredShow;
      final gridShows = !isWatchlist && !hasSearch && featuredShow != null
          ? visibleShows
                .where((show) => show.id != featuredShow.id)
                .take(11)
                .toList()
          : visibleShows.take(12).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isWatchlist && !hasSearch && featuredShow != null) ...[
            _buildFeaturedShow(featuredShow),
            const SizedBox(height: 26),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  isWatchlist
                      ? 'Watchlist kamu'
                      : hasSearch
                      ? 'Hasil pencarian'
                      : 'Serial populer',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF171717),
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${gridShows.length} serial',
                style: TextStyle(
                  color: isDark ? Colors.white54 : const Color(0xFF888888),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildShowGrid(gridShows, isDark),
        ],
      );
    });
  }

  Widget _buildFeaturedShow(TvShowModel show) {
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.DETAIL, arguments: show),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 220,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildNetworkImage(show.imageUrl, BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x00000000),
                      Color(0x33000000),
                      Color(0xE6000000),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'PILIHAN HARI INI',
                    style: TextStyle(
                      color: Color(0xFF171717),
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 12,
                bottom: 14,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            show.genres.take(2).join('  ·  ').toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.7,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            show.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFFFD166),
                                size: 16,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                show.rating > 0
                                    ? show.rating.toStringAsFixed(1)
                                    : 'Belum ada rating',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (show.releaseYear.isNotEmpty) ...[
                                const SizedBox(width: 9),
                                Text(
                                  show.releaseYear,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _saveButton(show),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShowGrid(List<TvShowModel> shows, bool isDark) {
    return GridView.builder(
      itemCount: shows.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 18,
        childAspectRatio: 0.66,
      ),
      itemBuilder: (context, index) {
        final show = shows[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GestureDetector(
                      onTap: () => Get.toNamed(Routes.DETAIL, arguments: show),
                      child: _buildNetworkImage(show.imageUrl, BoxFit.cover),
                    ),
                    Positioned(top: 8, right: 8, child: _saveButton(show)),
                    if (show.rating > 0)
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFFFD166),
                                size: 13,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                show.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              show.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF171717),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              [
                if (show.genres.isNotEmpty) show.genres.first,
                if (show.releaseYear.isNotEmpty) show.releaseYear,
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? Colors.white54 : const Color(0xFF888888),
                fontSize: 11,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _saveButton(TvShowModel show) {
    return Obx(() {
      final isSaved = controller.savedShowIds.contains(show.id);
      return Material(
        color: Colors.black.withValues(alpha: 0.48),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => controller.toggleSaved(show),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Image.asset(
              'assets/icon/icon_wathclish.png',
              width: 18,
              height: 18,
              color: isSaved ? const Color(0xFFFF6B6B) : Colors.white,
            ),
          ),
        ),
      );
    });
  }

  Widget _buildNetworkImage(String imageUrl, BoxFit fit) {
    if (imageUrl.isEmpty) return _imagePlaceholder();
    return Image.network(
      imageUrl,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: const Color(0xFFEAEAEA),
          alignment: Alignment.center,
          child: const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF777777),
            ),
          ),
        );
      },
      errorBuilder: (_, _, _) => _imagePlaceholder(),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFEAEAEA),
      alignment: Alignment.center,
      child: const Icon(
        Icons.movie_outlined,
        color: Color(0xFF999999),
        size: 32,
      ),
    );
  }

  Widget _buildLoadingState(bool isDark) {
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF252525) : const Color(0xFFE9E9E9),
      highlightColor: isDark ? const Color(0xFF353535) : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 210,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 24),
          Container(width: 150, height: 20, color: Colors.white),
          const SizedBox(height: 14),
          Row(
            children: List.generate(
              2,
              (_) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 190,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(width: 110, height: 13, color: Colors.white),
                      const SizedBox(height: 5),
                      Container(width: 70, height: 11, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1C) : const Color(0xFFFAFAFA),
        border: Border.all(
          color: isDark ? const Color(0xFF333333) : const Color(0xFFE7E7E7),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            color: Color(0xFF777777),
            size: 30,
          ),
          const SizedBox(height: 10),
          Text(
            controller.errorMessage.value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? Colors.white70 : const Color(0xFF555555),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: controller.refreshShows,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Coba lagi'),
            style: OutlinedButton.styleFrom(
              foregroundColor: isDark ? Colors.white : Colors.black,
              side: BorderSide(
                color: isDark ? Colors.white38 : const Color(0xFFBDBDBD),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    final isWatchlist = controller.selectedTab.value == 1;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 42),
      child: Center(
        child: Column(
          children: [
            Icon(
              isWatchlist ? Icons.bookmark_border_rounded : Icons.search_off,
              color: isDark ? Colors.white38 : const Color(0xFFAAAAAA),
              size: 38,
            ),
            const SizedBox(height: 12),
            Text(
              isWatchlist
                  ? 'Watchlist kamu masih kosong'
                  : 'Serial tidak ditemukan',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF333333),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              isWatchlist
                  ? 'Simpan serial dengan menekan ikon bookmark.'
                  : 'Coba judul atau kategori lainnya.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white54 : const Color(0xFF888888),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
