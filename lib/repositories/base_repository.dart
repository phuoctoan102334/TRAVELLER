import 'package:dio/dio.dart';
import '../services/storage_service.dart';
import '../core/constants/api_constants.dart';

class BaseRepository {
  late Dio dio;
  final StorageService _storageService = StorageService();

  BaseRepository() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30), // Tăng thời gian chờ cho DB SQL phản hồi
        receiveTimeout: const Duration(seconds: 30),
        contentType: 'application/json',
      ),
    );

    // Them Interceptor de tu dong dinh kem Token vao Header
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storageService.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          // Xu ly loi tap trung
          if (e.response?.statusCode == 401) {
            // Token het han hoac khong hop le
            _storageService.clearAll();
          }
          return handler.next(e);
        },
      ),
    );
  }
}
