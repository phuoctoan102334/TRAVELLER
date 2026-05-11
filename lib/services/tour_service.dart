import 'package:dio/dio.dart';
import '../models/tour_model.dart';
import '../core/constants/api_constants.dart';

class TourService {
  static final TourService _instance = TourService._internal();
  factory TourService() => _instance;
  TourService._internal();

  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  // Lấy danh sách Featured Tours
  Future<List<TourModel>> getTours() async {
    try {
      final response = await _dio.get('/api/tour/tours');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final List<dynamic> toursData = response.data['tours'];
        return toursData.map((json) => TourModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Lỗi lấy danh sách tours: $e');
      return [];
    }
  }

  // Lấy danh sách Yêu cầu tìm Guide (Trips)
  Future<List<Map<String, dynamic>>> getTrips() async {
    try {
      final response = await _dio.get('/api/tour/trips');
      if (response.statusCode == 200 && response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(response.data['trips']);
      }
      return [];
    } catch (e) {
      print('Lỗi lấy danh sách trips: $e');
      return [];
    }
  }

  // Lấy danh sách Trải nghiệm (Experiences)
  Future<List<Map<String, dynamic>>> getExperiences() async {
    try {
      final response = await _dio.get('/api/tour/experiences');
      if (response.statusCode == 200 && response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(response.data['experiences']);
      }
      return [];
    } catch (e) {
      print('Lỗi lấy danh sách experiences: $e');
      return [];
    }
  }
  
  // Lấy danh sách Tin tức (News)
  Future<List<Map<String, dynamic>>> getNews() async {
    try {
      final response = await _dio.get('/api/tour/news');
      if (response.statusCode == 200 && response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(response.data['news']);
      }
      return [];
    } catch (e) {
      print('Lỗi lấy danh sách news: $e');
      return [];
    }
  }

  // Lấy danh sách Hướng dẫn viên (Guides)
  Future<List<Map<String, dynamic>>> getGuides() async {
    try {
      final response = await _dio.get('/api/tour/guides');
      if (response.statusCode == 200 && response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(response.data['guides']);
      }
      return [];
    } catch (e) {
      print('Lỗi lấy danh sách guides: $e');
      return [];
    }
  }
  
  // Tìm kiếm tours và trips
  Future<Map<String, dynamic>> searchData(String query) async {
    try {
      final response = await _dio.get('/api/tour/search', queryParameters: {'q': query});
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data;
      }
      return {'tours': [], 'trips': []};
    } catch (e) {
      print('Lỗi tìm kiếm: $e');
      return {'tours': [], 'trips': []};
    }
  }
}
