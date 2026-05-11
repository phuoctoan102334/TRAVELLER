import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConstants {
  // Nếu chạy trên Web (Chrome), dùng localhost.
  // Nếu chạy trên Android Emulator, dùng 10.0.2.2.
  static const String _baseUrlWeb = 'http://localhost:3000';
  static const String _baseUrlMobile = 'http://10.0.2.2:3000';

  static String get baseUrl => kIsWeb ? _baseUrlWeb : _baseUrlMobile;
}
