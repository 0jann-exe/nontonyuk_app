import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/nonton_bottom_navigation.dart';
import '../../../data/models/watchlist_entry_model.dart';
import '../../../routes/app_routes.dart';
import '../../detail/bindings/detail_binding.dart';
import '../../detail/views/detail_view.dart';
import '../controllers/saved_controller.dart';

class SavedView extends GetView<SavedController> {
  const SavedView({super.key});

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
          'Watchlist & Catatan',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.errorMessage.value.isNotEmpty) {
                return _messageState(
                  controller.errorMessage.value,
                  isDark,
                  onLogin: () => Get.toNamed(Routes.LOGIN),
                );
              }

              final entries = controller.entries.toList(growable: false);
              if (entries.isEmpty) {
                return _messageState(
                  'Serial yang kamu simpan akan muncul di sini.',
                  isDark,
                  empty: true,
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                children: [
                  Text(
                    'Serial tersimpan di akun',
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF171717),
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${entries.length} serial · tersinkron dengan akunmu',
                    style: TextStyle(
                      color: isDark ? Colors.white54 : const Color(0xFF888888),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final entry in entries) ...[
                    _entryCard(entry, isDark),
                    const SizedBox(height: 11),
                  ],
                ],
              );
            }),
          ),
        ),
      ),
      bottomNavigationBar: NontonBottomNavigation(
        selectedIndex: 1,
        isDark: isDark,
        onSelected: (index) {
          if (index == 0) Get.offAllNamed(Routes.HOME);
          if (index == 2) Get.offAllNamed(Routes.PROFILE);
        },
      ),
    );
  }

  Widget _entryCard(WatchlistEntryModel entry, bool isDark) {
    final show = entry.show;
    return Material(
      color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        onTap: () => Get.to(
          () => const DetailView(),
          binding: DetailBinding(),
          arguments: show,
        ),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(
              color: isDark ? const Color(0xFF373737) : const Color(0xFFE5E5E5),
            ),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  width: 52,
                  height: 68,
                  child: show.imageUrl.isEmpty
                      ? _posterFallback(isDark)
                      : Image.network(
                          show.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _posterFallback(isDark),
                        ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            show.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF171717),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Hapus dari watchlist',
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          onPressed: () => controller.deleteEntry(show.id),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: isDark
                                ? Colors.white54
                                : const Color(0xFF777777),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _savedDate(entry),
                      style: TextStyle(
                        color: isDark
                            ? Colors.white54
                            : const Color(0xFF888888),
                        fontSize: 10,
                      ),
                    ),
                    if (entry.note.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF121212)
                              : const Color(0xFFF7F7F7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '“${entry.note}”',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark
                                ? Colors.white70
                                : const Color(0xFF555555),
                            fontSize: 11,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _savedDate(WatchlistEntryModel entry) {
    final date = entry.savedAt;
    if (date == null) return 'Tersimpan di akun';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return 'Disimpan ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Widget _messageState(
    String message,
    bool isDark, {
    bool empty = false,
    VoidCallback? onLogin,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              empty ? Icons.bookmark_border_rounded : Icons.lock_outline,
              size: 36,
              color: isDark ? Colors.white38 : const Color(0xFF999999),
            ),
            const SizedBox(height: 12),
            Text(
              empty ? 'Watchlist masih kosong' : 'Watchlist belum tersedia',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF171717),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white60 : const Color(0xFF777777),
                fontSize: 12,
              ),
            ),
            if (onLogin != null) ...[
              const SizedBox(height: 14),
              OutlinedButton(onPressed: onLogin, child: const Text('Masuk')),
            ],
          ],
        ),
      ),
    );
  }

  Widget _posterFallback(bool isDark) => Container(
    color: isDark ? const Color(0xFF303030) : const Color(0xFFEAEAEA),
    alignment: Alignment.center,
    child: Icon(
      Icons.movie_outlined,
      size: 20,
      color: isDark ? Colors.white38 : const Color(0xFF999999),
    ),
  );
}
