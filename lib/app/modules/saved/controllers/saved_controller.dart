import 'dart:async';

import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../data/models/watchlist_entry_model.dart';
import '../../../data/repository/watchlist_repository.dart';

class SavedController extends GetxController {
  SavedController(this._repository);

  final WatchlistRepository _repository;
  final entries = <WatchlistEntryModel>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  StreamSubscription<List<WatchlistEntryModel>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    final uid = AuthService.to.uid;
    if (uid.isEmpty) {
      isLoading.value = false;
      errorMessage.value = 'Masuk untuk melihat watchlist akun Anda.';
      return;
    }

    _subscription = _repository
        .watchEntries(uid)
        .listen(
          (nextEntries) {
            entries.assignAll(nextEntries);
            isLoading.value = false;
          },
          onError: (Object error) {
            if (entries.isEmpty) {
              errorMessage.value =
                  'Watchlist gagal dimuat. Periksa koneksi dan aturan Firestore.';
            }
            isLoading.value = false;
          },
          onDone: () => isLoading.value = false,
        );
  }

  Future<void> deleteEntry(int showId) async {
    final uid = AuthService.to.uid;
    if (uid.isEmpty) return;
    try {
      await _repository.deleteEntry(uid, showId);
      Get.snackbar(
        'Dihapus',
        'Serial dihapus dari watchlist.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      Get.snackbar(
        'Gagal menghapus',
        'Coba lagi beberapa saat.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
