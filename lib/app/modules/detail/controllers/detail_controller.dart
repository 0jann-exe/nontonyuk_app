import 'package:get/get.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/widgets/guest_login_snackbar.dart';
import '../../../data/models/tv_episode_model.dart';
import '../../../data/models/tv_show_model.dart';
import '../../../data/repository/tv_show_repository.dart';
import '../../../data/repository/watchlist_repository.dart';
import '../../../routes/app_routes.dart';

class DetailController extends GetxController {
  DetailController(this._showRepository, this._watchlistRepository);

  final TvShowRepository _showRepository;
  final WatchlistRepository _watchlistRepository;

  final show = Rxn<TvShowModel>();
  final episodes = <TvEpisodeModel>[].obs;
  final note = ''.obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final isSaved = false.obs;
  final errorMessage = ''.obs;
  final noteError = ''.obs;

  late final int showId;
  bool _saveAfterLogin = false;

  @override
  void onInit() {
    super.onInit();
    final argument = Get.arguments;
    if (argument is TvShowModel) {
      show.value = argument;
      showId = argument.id;
    } else if (argument is int) {
      showId = argument;
    } else if (argument is Map) {
      final showArgument = argument['show'];
      if (showArgument is TvShowModel) {
        show.value = showArgument;
        showId = showArgument.id;
      } else if (argument['showId'] is int) {
        showId = argument['showId'] as int;
      } else {
        showId = 0;
      }
      _saveAfterLogin = argument['saveAfterLogin'] == true;
    } else {
      showId = 0;
      errorMessage.value = 'Data serial tidak tersedia.';
      return;
    }
    if (showId <= 0) {
      errorMessage.value = 'Data serial tidak tersedia.';
      return;
    }
    loadDetails();
  }

  Future<void> loadDetails() async {
    if (showId <= 0) return;
    isLoading.value = true;
    errorMessage.value = '';
    final uid = AuthService.to.uid;

    try {
      final details = await _showRepository.fetchShowDetails(showId);
      if (isClosed) return;
      show.value = details;
    } on TvMazeApiException catch (error) {
      if (!isClosed) errorMessage.value = error.message;
    } on FormatException {
      if (!isClosed) errorMessage.value = 'Format detail serial tidak sesuai.';
    }

    try {
      episodes.assignAll(await _showRepository.fetchEpisodes(showId));
    } on TvMazeApiException catch (error) {
      if (!isClosed) errorMessage.value = error.message;
    } on FormatException {
      if (!isClosed) errorMessage.value = 'Format episode tidak sesuai.';
    }

    if (uid.isNotEmpty) {
      try {
        final entry = await _watchlistRepository.getEntry(uid, showId);
        if (!isClosed && entry != null) {
          isSaved.value = true;
          note.value = entry.note;
        }
      } catch (_) {
        if (!isClosed) {
          noteError.value = 'Catatan akun belum dapat dimuat.';
        }
      }
    }

    if (!isClosed) isLoading.value = false;
    if (_saveAfterLogin && !isSaved.value && AuthService.to.uid.isNotEmpty) {
      _saveAfterLogin = false;
      await saveToWatchlist();
    }
  }

  void updateNote(String value) {
    note.value = value;
  }

  Future<void> saveToWatchlist() async {
    final currentShow = show.value;
    if (currentShow == null || isSaving.value) return;

    final uid = AuthService.to.uid;
    if (uid.isEmpty) {
      showGuestLoginSnackbar();
      Get.toNamed(
        Routes.LOGIN,
        arguments: {
          'redirect': Routes.DETAIL,
          'show': currentShow,
          'saveAfterLogin': true,
        },
      );
      return;
    }

    isSaving.value = true;
    noteError.value = '';
    try {
      await _watchlistRepository.saveShow(uid, currentShow, note: note.value);
      isSaved.value = true;
      Get.snackbar(
        'Tersimpan',
        'Tersimpan di perangkat dan akan disinkronkan saat online.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      noteError.value = 'Gagal menyimpan. Periksa koneksi dan coba lagi.';
    } finally {
      isSaving.value = false;
    }
  }
}
