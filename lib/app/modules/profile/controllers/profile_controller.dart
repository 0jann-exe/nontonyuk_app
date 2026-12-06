import 'dart:async';

import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../data/models/watchlist_entry_model.dart';
import '../../../data/repository/watchlist_repository.dart';

class ProfileController extends GetxController {
  ProfileController(this._repository);

  final WatchlistRepository _repository;
  final entries = <WatchlistEntryModel>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  StreamSubscription<List<WatchlistEntryModel>>? _subscription;
  Worker? _authWorker;
  int _subscriptionGeneration = 0;

  int get savedCount => entries.length;
  int get notesCount =>
      entries.where((entry) => entry.note.trim().isNotEmpty).length;

  @override
  void onInit() {
    super.onInit();
    _listenToWatchlist();
    _authWorker = ever(AuthService.to.currentUser, (_) => _listenToWatchlist());
  }

  void _listenToWatchlist() {
    final generation = ++_subscriptionGeneration;
    final previousSubscription = _subscription;
    _subscription = null;
    if (previousSubscription != null) unawaited(previousSubscription.cancel());

    entries.clear();
    errorMessage.value = '';
    isLoading.value = true;
    final uid = AuthService.to.uid;
    if (uid.isEmpty) {
      isLoading.value = false;
      return;
    }

    _subscription = _repository
        .watchEntries(uid)
        .listen(
          (nextEntries) {
            if (generation != _subscriptionGeneration) return;
            entries.assignAll(nextEntries);
            isLoading.value = false;
            errorMessage.value = '';
          },
          onError: (Object error) {
            if (generation != _subscriptionGeneration) return;
            errorMessage.value = 'Ringkasan watchlist gagal dimuat.';
            isLoading.value = false;
          },
          onDone: () {
            if (generation == _subscriptionGeneration) {
              isLoading.value = false;
            }
          },
        );
  }

  @override
  void onClose() {
    _subscriptionGeneration++;
    _subscription?.cancel();
    _authWorker?.dispose();
    super.onClose();
  }
}
