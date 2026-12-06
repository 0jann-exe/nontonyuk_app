import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class TvMazeApiException implements Exception {
  const TvMazeApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DioClient {
  DioClient({Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = 'https://api.tvmaze.com'
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 15)
      ..sendTimeout = const Duration(seconds: 15)
      ..headers = const {'Accept': 'application/json'};

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          logPrint: (message) => debugPrint('[TVMAZE] $message'),
        ),
      );
    }
  }

  final Dio _dio;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<dynamic>(path, queryParameters: queryParameters);
    } on DioException catch (error) {
      throw TvMazeApiException(_messageFor(error));
    }
  }

  String _messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Koneksi ke TVMaze terlalu lama. Coba lagi.';
      case DioExceptionType.connectionError:
        return 'Tidak dapat terhubung ke internet.';
      case DioExceptionType.cancel:
        return 'Permintaan dibatalkan.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 404) return 'Data serial tidak ditemukan.';
        if (statusCode == 429) {
          return 'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.';
        }
        return 'TVMaze sedang bermasalah (HTTP $statusCode).';
      default:
        return 'Gagal memuat data dari TVMaze. Coba lagi.';
    }
  }
}
