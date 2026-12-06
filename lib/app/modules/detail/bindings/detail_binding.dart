import 'package:get/get.dart';

import '../../../core/network/dio_client.dart';
import '../../../data/local/hive_service.dart';
import '../../../data/remote/tv_show_remote_data_source.dart';
import '../../../data/remote/watchlist_firestore_data_source.dart';
import '../../../data/repository/tv_show_repository.dart';
import '../../../data/repository/watchlist_repository.dart';
import '../controllers/detail_controller.dart';

class DetailBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<DioClient>()) {
      Get.lazyPut<DioClient>(() => DioClient(), fenix: true);
    }
    if (!Get.isRegistered<TvShowRemoteDataSource>()) {
      Get.lazyPut<TvShowRemoteDataSource>(
        () => TvShowRemoteDataSourceImpl(Get.find<DioClient>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<TvShowRepository>()) {
      Get.lazyPut<TvShowRepository>(
        () => TvShowRepositoryImpl(
          Get.find<TvShowRemoteDataSource>(),
          Get.find<HiveService>(),
        ),
        fenix: true,
      );
    }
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

    Get.lazyPut<DetailController>(
      () => DetailController(
        Get.find<TvShowRepository>(),
        Get.find<WatchlistRepository>(),
      ),
    );
  }
}
