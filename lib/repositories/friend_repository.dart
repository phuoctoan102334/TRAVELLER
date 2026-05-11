import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

class FriendRepository {
  final Dio _dio;

  FriendRepository(this._dio);

  // Tìm kiếm người dùng
  Future<Map<String, dynamic>?> searchUser(String query, String currentUserId) async {
    try {
      final response = await _dio.post('/api/friend/search', data: {
        'query': query,
        'currentUserId': currentUserId,
      });
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['user'];
      }
    } catch (e) {
      debugPrint('Error searching user: $e');
    }
    return null;
  }

  // Gửi yêu cầu kết bạn
  Future<bool> sendFriendRequest(String senderId, String receiverId) async {
    try {
      final response = await _dio.post('/api/friend/send-request', data: {
        'senderId': senderId,
        'receiverId': receiverId,
      });
      return response.statusCode == 200 && response.data['success'] == true;
    } catch (e) {
      debugPrint('Error sending friend request: $e');
      return false;
    }
  }

  // Chấp nhận kết bạn
  Future<bool> acceptFriendRequest(String userId, String friendId) async {
    try {
      final response = await _dio.post('/api/friend/accept-request', data: {
        'userId': userId,
        'friendId': friendId,
      });
      return response.statusCode == 200 && response.data['success'] == true;
    } catch (e) {
      debugPrint('Error accepting friend request: $e');
      return false;
    }
  }

  // Lấy danh sách bạn bè
  Future<List<Map<String, dynamic>>> getFriends(String userId) async {
    try {
      final response = await _dio.get('/api/friend/list/$userId');
      if (response.statusCode == 200 && response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(response.data['friends']);
      }
    } catch (e) {
      debugPrint('Error getting friends: $e');
    }
    return [];
  }

  // Lấy danh sách yêu cầu kết bạn đang chờ
  Future<List<Map<String, dynamic>>> getPendingRequests(String userId) async {
    try {
      final response = await _dio.get('/api/friend/requests/$userId');
      if (response.statusCode == 200 && response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(response.data['requests']);
      }
    } catch (e) {
      debugPrint('Error getting pending requests: $e');
    }
    return [];
  }
}
