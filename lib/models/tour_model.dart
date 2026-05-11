class TourModel {
  final String id;
  final String title;
  final String imagePath;
  final String duration;
  final double rating;
  final String price;

  TourModel({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.duration,
    required this.rating,
    required this.price,
  });

  factory TourModel.fromJson(Map<String, dynamic> json) {
    return TourModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      imagePath: json['imagePath'] ?? '',
      duration: json['duration'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      price: json['price']?.toString() ?? '0.00',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imagePath': imagePath,
      'duration': duration,
      'rating': rating,
      'price': price,
    };
  }
}
