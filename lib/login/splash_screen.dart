import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../core/constants/colors_app.dart';
import '../core/constants/responsive.dart';
import '../screens/trips/onboarding_screen.dart';
import '../screens/main/main_screen.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isPrecached = false;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    // Load user data first
    final authService = context.read<AuthService>();
    final chatService = context.read<ChatService>();
    await authService.loadUser();
    
    if (authService.isAuthenticated) {
      chatService.init(authService.currentUser!.id);
    }
    
    // Then delay for splash effect
    await Future.delayed(const Duration(seconds: 3));
    
    if (mounted) {
      if (authService.isAuthenticated) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const OnboardingScreen()),
        );
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isPrecached) {
      _precacheAssets();
      _isPrecached = true;
    }
  }

  Future<void> _precacheAssets() async {
    // List of SVGs from Splash and Onboarding to pre-cache
    final svgAssets = [
      'assets/bars/dashed_line.svg',
      'assets/bars/Vector 2.svg',
      'assets/bars/cloud1.svg',
      'assets/bars/cloud.svg',
      'assets/bars/plane.svg',
      'assets/bars/Vector.svg',
      'assets/bars/Vector 4.svg',
      'assets/bars/Group.svg',
      'assets/bars/Group 1.svg',
      'assets/bars/Group-1.svg',
      'assets/bars/Logo.svg',
      'assets/onboarding/Vector 7.svg',
      'assets/onboarding/Vector 5.svg',
      'assets/onboarding/Group 108.svg',
      'assets/onboarding/Group 107.svg',
      'assets/onboarding/Vector 8.svg',
      'assets/onboarding/Group 98.svg',
      'assets/onboarding/Group 99.svg',
      'assets/onboarding/Group 101.svg',
      'assets/onboarding/Group 177.svg',
    ];

    // Robust way for Web and Mobile: Load asset bytes into memory bundle
    for (var asset in svgAssets) {
      try {
        await DefaultAssetBundle.of(context).load(asset);
      } catch (e) {
        debugPrint('Failed to precache asset: $asset');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Khởi tạo responsive
    Responsive.init(context);

    return Scaffold(
      backgroundColor: ColorsApp.primary,
      body: Stack(
        children: [
          // Đường bay nét đứt
          Positioned(
            top: Responsive.rh(165),
            left: Responsive.rw(0),
            child: SvgPicture.asset(
              'assets/bars/dashed_line.svg',
              width: Responsive.rw(209),
            ),
          ),
          // Đám mây góc trái
          Positioned(
            top: Responsive.rh(102),
            left: Responsive.rw(-10),
            child: SvgPicture.asset(
              'assets/bars/Vector 2.svg',
              width: Responsive.rw(94.57),
            ),
          ),
          // Đám mây góc phải
          Positioned(
            top: Responsive.rh(42),
            right: Responsive.rw(18.74),
            child: SvgPicture.asset(
              'assets/bars/cloud1.svg',
              width: Responsive.rw(91.26),
            ),
          ),
          Positioned(
            top: Responsive.rh(149),
            right: Responsive.rw(73),
            child: SvgPicture.asset(
              'assets/bars/cloud.svg',
              width: Responsive.rw(75),
            ),
          ),
          // Máy bay
          Positioned(
            top: Responsive.rh(104),
            right: Responsive.rw(103),
            child: SvgPicture.asset(
              'assets/bars/plane.svg',
              width: Responsive.rw(71.92),
            ),
          ),
          // Chiếc lá
          Positioned(
            top: Responsive.rh(549.68),
            left: Responsive.rw(238.23),
            child: SvgPicture.asset(
              'assets/bars/Vector.svg',
              width: Responsive.rw(140),
            ),
          ),
          // Nền lượn sóng
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SvgPicture.asset(
              'assets/bars/Vector 4.svg',
              fit: BoxFit.fitWidth,
            ),
          ),
          // Cụm lá trái
          Positioned(
            bottom: Responsive.rh(8.3),
            left: Responsive.rw(5.92),
            child: SvgPicture.asset(
              'assets/bars/Group.svg',
              width: Responsive.rw(54),
            ),
          ),
          Positioned(
            top: Responsive.rh(626.63),
            left: Responsive.rw(45),
            child: SvgPicture.asset(
              'assets/bars/Group 1.svg',
              width: Responsive.rw(52),
            ),
          ),
          // Cái nón
          Positioned(
            top: Responsive.rh(674.01),
            left: Responsive.rw(175),
            child: SvgPicture.asset(
              'assets/bars/Group-1.svg',
              width: Responsive.rw(96),
            ),
          ),
          // LOGO
          Center(
            child: SvgPicture.asset(
              'assets/bars/Logo.svg',
              width: Responsive.rw(205),
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
