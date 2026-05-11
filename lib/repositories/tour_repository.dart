import '../models/tour_model.dart';
import 'base_repository.dart';

class TourRepository extends BaseRepository {
  Future<List<TourModel>> getTopJourneys() async {
    try {
      // final response = await dio.get('/tours/top');
      await Future.delayed(const Duration(milliseconds: 500));

      // Dữ liệu mẫu để thay thế cho code cứng trong UI
      return [
        TourModel(
          id: "1", 
          title: "Top Journey 1", 
          imagePath: "assets/images/Group 19.png", 
          duration: "3 days",
          rating: 4.5,
          price: "400.00",
        ),
        TourModel(
          id: "2", 
          title: "Top Journey 2", 
          imagePath: "assets/images/Group 13.png", 
          duration: "2 days",
          rating: 4.8,
          price: "350.00",
        ),
      ];
    } catch (e) {
      return [];
    }
  }

  Future<List<TourModel>> getBestExperiences() async {
    try {
      // final response = await dio.get('/tours/experiences');
      await Future.delayed(const Duration(milliseconds: 500));

      return [
        TourModel(
          id: "exp1",
          title: "2 Hour Bicycle Tour exploring Hoian",
          imagePath: "assets/images/Mask Group-1.png",
          duration: "2 hours",
          rating: 5.0,
          price: "20.00",
        ),
        TourModel(
          id: "exp2",
          title: "1 day at Bana Hill",
          imagePath: "assets/images/Mask Group-2.png",
          duration: "1 day",
          rating: 4.9,
          price: "50.00",
        ),
      ];
    } catch (e) {
      return [];
    }
  }
}
