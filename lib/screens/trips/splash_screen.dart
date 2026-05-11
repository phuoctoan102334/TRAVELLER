import 'package:flutter/material.dart';
import 'dart:async';
import 'onboarding_screen.dart'; // Chuyển sang màn hình Onboarding sau 3s

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Cài đặt đồng hồ đếm ngược 3 giây
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // ================= 1. LỚP NỀN (BACKGROUND) =================
          Positioned.fill(
            child: Image.asset(
              'assets/images/Rectangle 1.png',
              fit: BoxFit.cover, // Phủ xanh toàn màn hình
            ),
          ),

          // ================= 2. BẦU TRỜI (CLOUDS & ĐƯỜNG BAY) =================
          // Đám mây góc trên bên phải
          Positioned(
            top: size.height * 0.05,
            right: size.width * 0.1,
            child: Image.asset('assets/images/Vector 2.png', width: 90),
          ),
          // Đám mây bên trái
          Positioned(
            top: size.height * 0.12,
            left: size.width * 0.05,
            child: Image.asset('assets/images/Vector 5.png', width: 80),
          ),
          // Đám mây nhỏ gần máy bay
          Positioned(
            top: size.height * 0.22,
            right: size.width * 0.2,
            child: Image.asset('assets/images/Vector 6.png', width: 70),
          ),
          // Đường bay nét đứt uốn lượn
          Positioned(
            top: size.height * 0.18,
            left: -20,
            child: Image.asset('assets/images/Vector 1.png', width: size.width * 0.8),
          ),

          // MÁY BAY (Vừa được thêm vào)
          Positioned(
            top: size.height * 0.15,
            right: size.width * 0.25,
            child: Image.asset('assets/images/Vector.png', width: 50),
          ),

          // ================= 3. MẶT ĐẤT (HILLS, LEAVES, HAT) =================
          // Đồi núi trập trùng (Vector 4)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Image.asset('assets/images/Vector 4.png', fit: BoxFit.cover),
          ),
          // Chiếc lá cao bên trái
          Positioned(
            bottom: -20,
            left: 20,
            child: Image.asset('assets/images/Group.png', height: 180),
          ),
          // Chiếc lá nhỏ bên trái (đè lên lá cao)
          Positioned(
            bottom: -10,
            left: -15,
            child: Image.asset('assets/images/Group 1.png', height: 100),
          ),
          // Chiếc nón vàng
          Positioned(
            bottom: size.height * 0.07,
            right: size.width * 0.28,
            child: Image.asset('assets/images/Group-1.png', width: 80),
          ),

          // LÁ DƯƠNG XỈ BÊN PHẢI (Vừa được thêm vào)
          Positioned(
            bottom: -10,
            right: -20,
            child: Image.asset('assets/images/Vector-1.png', height: 180),
          ),

          // ================= 4. LOGO TRUNG TÂM =================
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 50), // Nâng logo lên một chút cho cân đối
              child: Image.asset('assets/images/Logo.png', width: 220),
            ),
          ),
        ],
      ),
    );
  }
}