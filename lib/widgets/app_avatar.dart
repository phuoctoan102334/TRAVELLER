import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../core/constants/app_constants.dart';

class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final Border? border;
  final VoidCallback? onTap;
  final bool showCameraIcon;

  const AppAvatar({
    super.key,
    this.imageUrl,
    this.radius = 40,
    this.border,
    this.onTap,
    this.showCameraIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: border,
            ),
            child: CircleAvatar(
              radius: radius,
              backgroundColor: Colors.grey[200],
              backgroundImage: _getProvider(),
              onBackgroundImageError: (exception, stackTrace) {
                debugPrint('Error loading avatar: $exception');
              },
            ),
          ),
          if (showCameraIcon)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFF00C99E), // AppTheme.primaryColor
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: radius * 0.4,
                ),
              ),
            ),
        ],
      ),
    );
  }

  ImageProvider _getProvider() {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return const AssetImage(AppConstants.assetDefaultUser);
    }
    
    // Nếu là URL thật từ internet hoặc Blob URL trên Web
    if (imageUrl!.startsWith('http') || imageUrl!.startsWith('blob:')) {
      return NetworkImage(imageUrl!);
    }
    
    // Xử lý ảnh chọn từ máy (Gallery) trên các nền tảng
    if (kIsWeb) {
      // Trên Web, đôi khi đường dẫn trả về không có tiền tố http, 
      // nhưng bản chất vẫn là một URL hợp lệ cho trình duyệt.
      return NetworkImage(imageUrl!);
    } else {
      // Trên Mobile, dùng FileImage bình thường
      final file = File(imageUrl!);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }
    
    return const AssetImage(AppConstants.assetDefaultUser);
  }
}
