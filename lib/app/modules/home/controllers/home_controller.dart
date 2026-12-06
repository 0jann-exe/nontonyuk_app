import 'dart:async';

import 'package:get/get.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/widgets/guest_login_snackbar.dart';
import '../../../data/local/hive_service.dart';
import '../../../data/models/tv_show_model.dart';
import '../../../data/repository/tv_show_repository.dart';
import '../../../data/repository/watchlist_repository.dart';
import '../../../routes/app_routes.dart';

class HomeController extends GetxController {
  HomeController(this._repository, this._watchlistRepository);

  final TvShowRepository _repository;
  final WatchlistRepository _watchlistRepository;

  final catalog = <TvShowModel>[].obs;
  final shows = <TvShowModel>[].obs;
  final savedShowIds = <int>{}.obs;
  final searchQuery = ''.obs;
  final selectedGenre = 'Semua'.obs;
  final selectedTab = 0.obs;
  final isLoading = false.obs;
  final isSearching = false.obs;
  final errorMessage = ''.obs;

  Timer? _searchTimer;
  int _searchRequestId = 0;
  StreamSubscription<InternetStatus>? _internetStatusSubscription;
  StreamSubscription? _watchlistSubscription;
  Worker? _authWorker;
  bool? _isOnline;

  List<String> get genres {
    final availableGenres =
        catalog.expand((show) => show.genres).toSet().toList()..sort();
    return ['Semua', ...availableGenres.map(_genreLabel)];
  }

  @override
  void onInit() {
    super.onInit();
    _listenToInternetStatus();
    _listenToWatchlist();
    _authWorker = ever(AuthService.to.currentUser, (_) {
      _listenToWatchlist();
    });
    final cachedShows = _repository.getCachedShows();
    catalog.assignAll(cachedShows);
    shows.assignAll(cachedShows);
    loadShows();

    final arguments = Get.arguments;
    final saveShow = arguments is Map && arguments['saveShow'] is TvShowModel
        ? arguments['saveShow'] as TvShowModel
        : null;
    if (saveShow != null) unawaited(_saveAfterLogin(saveShow));
  }

  @override
  void onClose() {
    _searchTimer?.cancel();
    _internetStatusSubscription?.cancel();
    _watchlistSubscription?.cancel();
    _authWorker?.dispose();
    super.onClose();
  }

  void _listenToInternetStatus() {
    _internetStatusSubscription = InternetConnection().onStatusChange.listen((
      status,
    ) {
      if (isClosed) return;

      final isOnline = status == InternetStatus.connected;
      final wasOnline = _isOnline;
      _isOnline = isOnline;
      if (wasOnline == isOnline) return;

      if (!isOnline) {
        Get.snackbar(
          'Mode offline',
          'Koneksi internet terputus.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else if (wasOnline == false) {
        Get.snackbar(
          'Kembali online',
          'Koneksi internet sudah tersedia.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    });
  }

  Future<void> _listenToWatchlist() async {
    await _watchlistSubscription?.cancel();
    savedShowIds.clear();
    final uid = AuthService.to.uid;
    if (uid.isEmpty) return;
    _watchlistSubscription = _watchlistRepository
        .watchEntries(uid)
        .listen(
          (entries) {
            savedShowIds.assignAll(entries.map((entry) => entry.show.id));
          },
          onError: (Object error) {
            Get.snackbar(
              'Watchlist tidak tersedia',
              'Periksa koneksi dan aturan akses Firestore.',
              snackPosition: SnackPosition.BOTTOM,
            );
          },
        );
  }

  TvShowModel? get featuredShow {
    final filtered = _filterByGenre(catalog);
    return filtered.isEmpty ? null : filtered.first;
  }

  List<TvShowModel> get visibleShows {
    final source = selectedTab.value == 1
        ? catalog.where((show) => savedShowIds.contains(show.id)).toList()
        : shows.toList();

    if (selectedGenre.value == 'Semua') return source;
    return _filterByGenre(source);
  }

  List<TvShowModel> _filterByGenre(Iterable<TvShowModel> source) {
    final genre = _genreValue(selectedGenre.value);
    if (genre == 'Semua') return source.toList();
    return source
        .where((show) => show.genres.any((item) => item == genre))
        .toList();
  }

  String _genreLabel(String genre) =>
      genre == 'Science-Fiction' ? 'Sci-Fi' : genre;

  String _genreValue(String label) =>
      label == 'Sci-Fi' ? 'Science-Fiction' : label;

  Future<void> loadShows() async {
    if (isLoading.value) return;
    isLoading.value = catalog.isEmpty;
    errorMessage.value = '';

    try {
      final result = await _repository.fetchShows();
      if (isClosed) return;
      catalog.assignAll(result);
      if (searchQuery.value.trim().isEmpty) {
        shows.assignAll(result);
      }
    } on TvMazeApiException catch (error) {
      if (!isClosed) errorMessage.value = error.message;
    } on FormatException {
      if (!isClosed) errorMessage.value = 'Format data serial tidak sesuai.';
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  Future<void> refreshShows() async {
    final query = searchQuery.value.trim();
    if (query.isNotEmpty) {
      _searchTimer?.cancel();
      await _searchShows(query);
    } else {
      await loadShows();
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    _searchTimer?.cancel();
    _searchRequestId++;

    if (query.trim().isEmpty) {
      isSearching.value = false;
      errorMessage.value = '';
      shows.assignAll(catalog);
      return;
    }

    isSearching.value = true;
    errorMessage.value = '';
    final normalizedQuery = query.trim().toLowerCase();
    shows.assignAll(
      _repository.getCachedShows().where(
        (show) => show.name.toLowerCase().contains(normalizedQuery),
      ),
    );
    _searchTimer = Timer(
      const Duration(milliseconds: 400),
      () => _searchShows(query.trim()),
    );
  }

  Future<void> _searchShows(String query) async {
    if (query.isEmpty) return;

    final requestId = ++_searchRequestId;
    isSearching.value = true;
    errorMessage.value = '';

    try {
      final result = await _repository.searchShows(query);
      if (isClosed || requestId != _searchRequestId) return;
      shows.assignAll(result);
    } on TvMazeApiException catch (error) {
      if (!isClosed && requestId == _searchRequestId) {
        errorMessage.value = error.message;
        shows.clear();
      }
    } on FormatException {
      if (!isClosed && requestId == _searchRequestId) {
        errorMessage.value = 'Format hasil pencarian tidak sesuai.';
        shows.clear();
      }
    } finally {
      if (!isClosed && requestId == _searchRequestId) {
        isSearching.value = false;
      }
    }
  }

  void selectGenre(String genre) {
    selectedGenre.value = genre;
  }

  Future<void> toggleTheme() => HiveService.to.toggleTheme();

  void selectTab(int index) {
    selectedTab.value = index;
    selectedGenre.value = 'Semua';
  }

  Future<void> toggleSaved(TvShowModel show) async {
    final uid = AuthService.to.uid;
    if (uid.isEmpty) {
      showGuestLoginSnackbar();
      Get.toNamed(
        Routes.LOGIN,
        arguments: {'redirect': Routes.HOME, 'saveShow': show},
      );
      return;
    }

    try {
      if (savedShowIds.contains(show.id)) {
        await _watchlistRepository.deleteEntry(uid, show.id);
      } else {
        await _watchlistRepository.saveShow(uid, show, note: '');
        Get.snackbar(
          'Watchlist',
          'Film berhasil disimpan ke watchlist.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (_) {
      Get.snackbar(
        'Watchlist gagal diperbarui',
        'Coba lagi. Pastikan akses Firestore sudah dikonfigurasi.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _saveAfterLogin(TvShowModel show) async {
    final uid = AuthService.to.uid;
    if (uid.isEmpty || savedShowIds.contains(show.id)) return;
    try {
      await _watchlistRepository.saveShow(uid, show, note: '');
      savedShowIds.add(show.id);
      Get.snackbar(
        'Watchlist',
        'Film berhasil disimpan ke watchlist.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      Get.snackbar(
        'Watchlist gagal diperbarui',
        'Serial belum dapat disimpan. Coba lagi.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
