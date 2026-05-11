import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import '../constants/api_constants.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';
import '../../services/storage_service.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/chat_repository.dart';
import '../../repositories/friend_repository.dart';

final getIt = GetIt.instance;

void setupLocator() {
  // Dio
  getIt.registerLazySingleton<Dio>(() => Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  ));

  // Repositories
  getIt.registerLazySingleton<StorageService>(() => StorageService());
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(getIt<StorageService>(), getIt<AuthService>()),
  );
  getIt.registerLazySingleton<ChatRepository>(() => ChatRepository(getIt<Dio>()));
  getIt.registerLazySingleton<FriendRepository>(() => FriendRepository(getIt<Dio>()));

  // Services
  getIt.registerLazySingleton<AuthService>(() => AuthService(getIt<Dio>()));
  getIt.registerLazySingleton<ChatService>(() => ChatService(getIt<ChatRepository>()));
}
