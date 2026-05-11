import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint, ChangeNotifier;
import '../models/user_model.dart';
import 'storage_service.dart';
import '../core/constants/app_constants.dart';

// Refactored: Sử dụng ChangeNotifier để quản lý state reactive theo Rule 8 & 11
class AuthService extends ChangeNotifier {
  final Dio _dio;

  // DI: Nhận Dio từ ngoài để dễ test và bảo trì theo tiêu chuẩn Senior Dev
  AuthService(this._dio);

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  bool get isAuthenticated => _currentUser != null;

  // Đăng ký tài khoản
  Future<bool> register({
    required String email,
    required String password,
    String? name,
    String? phone,
    String? userRole,
  }) async {
    try {
      final response = await _dio.post(
        '/api/auth/register',
        data: {
          'email': email.trim().toLowerCase(),
          'password': password,
          'fullName': name,
          'phone': phone,
          'role': userRole ?? 'user',
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        _currentUser = UserModel(
          id: response.data['id']?.toString() ?? '', 
          email: email,
          fullName: name,
          phone: phone,
          role: userRole,
        );
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Lỗi đăng ký: $e');
      return false;
    }
  }

  // Đăng nhập
  Future<UserModel?> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/api/auth/login',
        data: {'email': email.trim().toLowerCase(), 'password': password},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final userData = response.data['user'];
        _currentUser = UserModel(
          id: userData['id'].toString(),
          email: userData['email'],
          fullName: userData['fullName'],
          avatarUrl: userData['avatarUrl'],
          role: userData['role'],
          phone: userData['phone'],
          address: userData['address'],
        );
        
        // Persistence: Lưu vào local storage khi đăng nhập thành công
        final storage = StorageService();
        await storage.saveUserPref(jsonEncode(_currentUser!.toJson()));
        
        notifyListeners();
        return _currentUser;
      }
      return null;
    } catch (e) {
      debugPrint('Lỗi đăng nhập: $e');
      return null;
    }
  }

  // Cập nhật Profile
  Future<bool> updateProfile({
    String? fullName,
    String? phone,
    String? address,
    String? avatarUrl,
  }) async {
    if (_currentUser == null) return false;

    try {
      final Map<String, dynamic> formDataMap = {
        'id': _currentUser!.id,
        'fullName': fullName,
        'phone': phone,
        'address': address,
      };

      // Xử lý avatar: Nếu là file local hoặc blob (Web) thì upload
      if (avatarUrl != null) {
        if (avatarUrl.startsWith('blob:') || !avatarUrl.startsWith('http')) {
          try {
            if (kIsWeb && avatarUrl.startsWith('blob:')) {
               // Trên Web, dùng MultipartFile.fromBytes nếu cần, 
               // nhưng Dio trên Web hỗ trợ gửi XFile hoặc đường dẫn blob trực tiếp trong FormData
               formDataMap['avatar'] = await MultipartFile.fromFile(avatarUrl);
            } else {
               formDataMap['avatar'] = await MultipartFile.fromFile(avatarUrl);
            }
          } catch (e) {
            debugPrint('Lỗi chuẩn bị file ảnh: $e');
          }
        } else {
          formDataMap['avatarUrl'] = avatarUrl;
        }
      }

      final response = await _dio.post(
        '/api/auth/update-profile',
        data: FormData.fromMap(formDataMap),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        // Lấy URL mới từ server nếu có (trong trường hợp upload file)
        final serverAvatarUrl = response.data['avatarUrl'] ?? avatarUrl;
        
        _currentUser = UserModel(
          id: _currentUser!.id,
          email: _currentUser!.email,
          fullName: fullName ?? _currentUser!.fullName,
          avatarUrl: serverAvatarUrl ?? _currentUser!.avatarUrl,
          role: _currentUser!.role,
          phone: phone ?? _currentUser!.phone,
          address: address ?? _currentUser!.address,
        );
        
        // Persistence: Lưu lại vào local storage sau khi cập nhật thành công
        final storage = StorageService();
        await storage.saveUserPref(jsonEncode(_currentUser!.toJson()));
        
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Lỗi cập nhật profile: $e');
      return false;
    }
  }

  // Load user from local storage (Persistence)
  Future<void> loadUser() async {
    try {
      final storage = StorageService();
      final userJson = await storage.getUserPref();
      if (userJson != null) {
        _currentUser = UserModel.fromJson(jsonDecode(userJson));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Lỗi load user: $e');
    }
  }

  // Cập nhật phí và thời gian (Guide Settings)
  Future<bool> saveGuideSettings({
    required String email,
    required Map<String, String> fees,
    required String availableTime,
  }) async {
    try {
      final response = await _dio.post(
        '/api/auth/update-guide-settings',
        data: {'email': email, 'fees': fees, 'availableTime': availableTime},
      );

      return response.statusCode == 200 && response.data['success'] == true;
    } catch (e) {
      debugPrint('Lỗi lưu cài đặt guide: $e');
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
