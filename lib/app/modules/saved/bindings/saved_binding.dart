import 'package:get/get.dart';

import '../../../data/local/hive_service.dart';
import '../../../data/remote/watchlist_firestore_data_source.dart';
import '../../../data/repository/watchlist_repository.dart';
import '../controllers/saved_controller.dart';

class SavedBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<WatchlistFirestoreDataSource>()) {
      Get.lazyPut<WatchlistFirestoreDataSource>(
        WatchlistFirestoreDataSource.new,
        fenix: true,
      );
    }
    if (!Get.isRegistered<WatchlistRepository>()) {
      Get.lazyPut<WatchlistRepository>(
        () => WatchlistRepositoryImpl(
          Get.find<WatchlistFirestoreDataSource>(),
          Get.find<HiveService>(),
        ),
        fenix: true,
      );
    }
    Get.lazyPut<SavedController>(
      () => SavedController(Get.find<WatchlistRepository>()),
    );
  }
}
