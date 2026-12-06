import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/widgets/nonton_bottom_navigation.dart';
import '../../../data/local/hive_service.dart';
import '../../../routes/app_routes.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = isDark ? Colors.white : const Color(0xFF171717);
    final muted = isDark ? Colors.white60 : const Color(0xFF777777);
    final border = isDark ? const Color(0xFF333333) : const Color(0xFFE7E7E7);
    final surface = isDark ? const Color(0xFF1C1C1C) : const Color(0xFFFAFAFA);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              children: [
                _buildHeader(foreground),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
                    children: [
                      Obx(
                        () => _buildAccountCard(
                          AuthService.to.currentUser.value,
                          isDark,
                          foreground,
                          muted,
                          border,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildStatsCard(isDark, foreground, muted, border),
                      const SizedBox(height: 18),
                      Text(
                        'Preferensi & Akun',
                        style: TextStyle(color: muted, fontSize: 11),
                      ),
                      const SizedBox(height: 8),
                      _buildPreferencesCard(foreground, muted, border, surface),
                      const SizedBox(height: 20),
                      _buildLogoutButton(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NontonBottomNavigation(
        selectedIndex: 2,
        isDark: isDark,
        onSelected: (index) {
          if (index == 0) Get.offAllNamed(Routes.HOME);
          if (index == 1) Get.offAllNamed(Routes.SAVED);
        },
      ),
    );
  }

  Widget _buildHeader(Color foreground) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(2),
            ),
            child: Image.asset('assets/logo/logo_app.png'),
          ),
          const SizedBox(width: 8),
          Text(
            'Profil',
            style: TextStyle(
              color: foreground,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Obx(
            () => IconButton(
              tooltip: HiveService.to.isDarkMode.value
                  ? 'Ganti ke mode terang'
                  : 'Ganti ke mode gelap',
              visualDensity: VisualDensity.compact,
              onPressed: HiveService.to.toggleTheme,
              icon: Icon(
                HiveService.to.isDarkMode.value
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                color: foreground,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard(
    User? user,
    bool isDark,
    Color foreground,
    Color muted,
    Color border,
  ) {
    final name = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : 'Pengguna NontonYuk';
    final email = user?.email ?? '-';
    final initials = _initials(name);

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1C) : const Color(0xFFFAFAFA),
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.black,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: muted,
                    fontSize: 9,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Bergabung ${_joinedDate(user?.metadata.creationTime)}',
                  style: TextStyle(
                    color: muted,
                    fontSize: 9,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE8FFF5),
              border: Border.all(color: const Color(0xFFB7F0D8)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 5, color: Color(0xFF13B981)),
                SizedBox(width: 4),
                Text(
                  'Aktif',
                  style: TextStyle(
                    color: Color(0xFF138A62),
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(
    bool isDark,
    Color foreground,
    Color muted,
    Color border,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1C) : const Color(0xFFFAFAFA),
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Obx(() {
        final loading = controller.isLoading.value;
        final hasError = controller.errorMessage.value.isNotEmpty;
        final failedWithoutCache = hasError && controller.entries.isEmpty;
        final savedCount = loading
            ? '...'
            : failedWithoutCache
            ? '--'
            : '${controller.savedCount}';
        final notesCount = loading
            ? '...'
            : failedWithoutCache
            ? '--'
            : '${controller.notesCount}';
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _statColumn(
                    'Serial Tersimpan',
                    savedCount,
                    foreground,
                    muted,
                  ),
                ),
                Container(width: 1, height: 34, color: border),
                Expanded(
                  child: _statColumn(
                    'Catatan Pribadi',
                    notesCount,
                    foreground,
                    muted,
                  ),
                ),
              ],
            ),
            if (failedWithoutCache) ...[
              const SizedBox(height: 7),
              Text(
                controller.errorMessage.value,
                style: const TextStyle(color: Color(0xFFC54141), fontSize: 9),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _statColumn(
    String label,
    String value,
    Color foreground,
    Color muted,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: muted, fontSize: 9)),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: foreground,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesCard(
    Color foreground,
    Color muted,
    Color border,
    Color surface,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          _preferenceRow(
            iconPath: 'assets/icon/icon_bahasa.png',
            title: 'Bahasa',
            trailing: 'Bahasa Indonesia',
            foreground: foreground,
            muted: muted,
          ),
          Divider(height: 1, thickness: 1, color: border),
          InkWell(
            onTap: () => Get.toNamed(Routes.SAVED),
            borderRadius: BorderRadius.circular(6),
            child: _preferenceRow(
              iconPath: 'assets/icon/icon_wathclish.png',
              title: 'Kelola Watchlist & Catatan',
              trailing: '',
              foreground: foreground,
              muted: muted,
              showArrow: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _preferenceRow({
    required String iconPath,
    required String title,
    required String trailing,
    required Color foreground,
    required Color muted,
    bool showArrow = false,
  }) {
    return SizedBox(
      height: 40,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9),
        child: Row(
          children: [
            Image.asset(iconPath, width: 13, height: 13, color: muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(color: foreground, fontSize: 9),
              ),
            ),
            if (trailing.isNotEmpty)
              Text(
                trailing,
                style: TextStyle(
                  color: muted,
                  fontSize: 8,
                  fontFamily: 'monospace',
                ),
              ),
            if (showArrow) Icon(Icons.chevron_right, size: 16, color: muted),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      height: 38,
      child: OutlinedButton.icon(
        onPressed: AuthService.to.logout,
        icon: Image.asset(
          'assets/icon/icon_logout.png',
          width: 13,
          height: 13,
          color: const Color(0xFFE53935),
        ),
        label: const Text(
          'Keluar dari Akun',
          style: TextStyle(
            color: Color(0xFFE53935),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFFFB8B8)),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  String _joinedDate(DateTime? date) {
    if (date == null) return '-';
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
    return '${months[date.month - 1]} ${date.year}';
  }
}
