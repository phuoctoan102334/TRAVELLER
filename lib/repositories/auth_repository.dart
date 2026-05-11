import 'dart:convert';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';
import 'base_repository.dart';

class AuthRepository extends BaseRepository {
  final StorageService _storageService;
  final AuthService _authService;

  AuthRepository(this._storageService, this._authService);

  Future<UserModel?> login(String email, String password) async {
    try {
      final user = await _authService.login(email, password);
      
      if (user != null) {
        await _storageService.saveToken("mock_jwt_token_for_mssql");
        await _storageService.saveUserPref(jsonEncode(user.toJson()));
        return user;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> register(Map<String, dynamic> data) async {
    try {
      return await _authService.register(
        email: data['email'],
        password: data['password'],
        name: data['fullName'],
        userRole: data['role'],
      );
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    _authService.logout();
    await _storageService.clearAll();
  }
}
