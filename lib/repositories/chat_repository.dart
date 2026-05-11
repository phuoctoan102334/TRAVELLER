import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/message_model.dart';

class ChatRepository {
  final Dio _dio;

  ChatRepository(this._dio);

  // Lấy danh sách các phòng chat (cả cá nhân và nhóm)
  Future<List<Map<String, dynamic>>> getRooms(String userId) async {
    try {
      final response = await _dio.get('/api/chat/rooms/$userId');
      if (response.statusCode == 200 && response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(response.data['rooms']);
      }
    } catch (e) {
      debugPrint('Error getting rooms: $e');
    }
    return [];
  }

  // Lấy lịch sử chat từ Backend
  Future<List<MessageModel>> getChatHistory(String userId, String otherId) async {
    try {
      final response = await _dio.get('/api/chat/history/$userId/$otherId');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final List messagesJson = response.data['messages'];
        return messagesJson.map((j) => MessageModel.fromJson(j)).toList();
      }
    } catch (e) {
      throw Exception('Failed to load chat history: $e');
    }
    return [];
  }

  // Upload media
  Future<String?> uploadMedia(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'media': await MultipartFile.fromFile(filePath),
      });
      
      final response = await _dio.post('/api/chat/upload', data: formData);
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['mediaUrl'];
      }
    } catch (e) {
      return null;
    }
    return null;
  }
}
