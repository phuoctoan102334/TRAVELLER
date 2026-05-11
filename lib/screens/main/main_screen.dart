import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../core/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';
import 'explore_screen.dart';
import '../trips/my_trips_screen.dart';
import '../profile/profile_screen.dart';
import '../chat/chat_screen.dart';
import 'notifications_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Optimized: Lazy loading mechanism giúp tiết kiệm tài nguyên theo Rule 4 & 8
  final Map<int, Widget> _renderedPages = {};

  @override
  void initState() {
    super.initState();
    // Bắt buộc load trang Explore đầu tiên ngay khi vào MainScreen
    _getPage(0);
    
    // Khởi tạo ChatService ngay khi vào MainScreen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authService = context.read<AuthService>();
      if (authService.currentUser != null) {
        context.read<ChatService>().init(authService.currentUser!.id);
      }
    });
  }

  Widget _getPage(int index) {
    if (!_renderedPages.containsKey(index)) {
      switch (index) {
        case 0:
          _renderedPages[index] = const ExploreScreen();
          break;
        case 1:
          _renderedPages[index] = const MyTripsScreen();
          break;
        case 2:
          _renderedPages[index] = const ChatScreen();
          break;
        case 3:
          _renderedPages[index] = const NotificationsScreen();
          break;
        case 4:
          _renderedPages[index] = const ProfileScreen();
          break;
      }
    }
    return _renderedPages[index]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: List.generate(5, (index) {
          // Only render the page if it has been visited at least once
          return _renderedPages.containsKey(index) 
              ? _getPage(index) 
              : const SizedBox.shrink();
        }),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, -2),
              blurRadius: 10,
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: AppTheme.textSecondaryColor,
          showSelectedLabels: true,
          showUnselectedLabels: false,
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
              _getPage(index); // Ensure page is initialized
            });
          },
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore),
              label: 'Explore',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.location_on_outlined),
              activeIcon: Icon(Icons.location_on),
              label: 'Trips',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              activeIcon: Icon(Icons.chat),
              label: 'Chat',
            ),
            _buildNotificationItem(),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNotificationItem() {
    return BottomNavigationBarItem(
      icon: _buildBadgeIcon(Icons.notifications_none),
      activeIcon: _buildBadgeIcon(Icons.notifications),
      label: 'Notifications',
    );
  }

  Widget _buildBadgeIcon(IconData icon) {
    return Stack(
      children: [
        Icon(icon),
        Positioned(
          right: 0,
          top: 0,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: AppColors.error,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(
              minWidth: 14,
              minHeight: 14,
            ),
            child: const Text(
              '2',
              style: TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
