import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_avatar.dart';
import '../../core/constants/app_constants.dart';
import 'settings_screen.dart';
import 'my_experiences_screen.dart';
import 'photo_picker_screen.dart';
import '../main/tour_detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _pickAvatar() async {
    final String? selectedUrl = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const PhotoPickerScreen()),
    );

    if (selectedUrl != null && mounted) {
      final authService = context.read<AuthService>();
      final user = authService.currentUser;
      if (user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Updating profile picture...')),
        );

        final success = await authService.updateProfile(
          avatarUrl: selectedUrl,
        );

        if (mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile picture updated!')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to update profile picture')),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthService auth) => auth.currentUser);
    final displayName = user?.fullName ?? 'User Name';
    final userRole = user?.role ?? 'Traveler';
    final avatarUrl = user?.avatarUrl;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            SizedBox(
              height: 244,
              child: Stack(
                children: [
                  // Cover Image
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(AppConstants.defaultCover),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  // Settings Icon
                  Positioned(
                    top: 40,
                    right: 16,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.settings, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                  // Avatar
                  Positioned(
                    bottom: 0,
                    left: 24,
                    child: AppAvatar(
                      imageUrl: avatarUrl,
                      radius: 42,
                      border: Border.all(color: Colors.white, width: 3),
                      showCameraIcon: true,
                      onTap: _pickAvatar,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Name and Rating
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        userRole.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Languages
            _buildSectionHeader('Languages', onEdit: () {}),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Wrap(
                spacing: 8,
                children: [
                  _buildChip('Vietnamese'),
                  _buildChip('English'),
                  _buildChip('Korean'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Introduction
            _buildSectionHeader('Introduction', onEdit: () {}),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondaryColor,
                  height: 1.5,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Fee Section
            _buildSectionHeader('Fee', onEdit: () {}),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.borderLightColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildFeeRow('1 - 3 Travelers', r'$10/hour', isFirst: true),
                    _buildFeeRow('4 - 6 Travelers', r'$14/hour'),
                    _buildFeeRow('7 - 9 Travelers', r'$17/hour'),
                    _buildFeeRow('10 - 14 Travelers', r'$22/hour', isLast: true),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // My Experiences
            _buildSectionHeader(
              'My Experiences',
              showArrow: true,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MyExperiencesScreen()),
                );
              },
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 24, bottom: 8),
              child: Row(
                children: [
                  _buildExperienceCard(
                    '2 Hour Bicycle Tour exploring Hoi An',
                    'Hoi An, Vietnam',
                    'Jan 25, 2020',
                    '1234',
                    'https://images.unsplash.com/photo-1555412654-72a95a495858?w=400',
                  ),
                  const SizedBox(width: 16),
                  _buildExperienceCard(
                    'Food tour in Danang',
                    'Danang, Vietnam',
                    'Jan 20, 2020',
                    '234',
                    'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400',
                  ),
                  const SizedBox(width: 24),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Reviews
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Reviews',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimaryColor,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'SEE MORE',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            _buildReviewItem(
              'Pena Valdez',
              5,
              'Jan 22, 2020',
              'Lorem Ipsum is simply dummy text of the printing and typesetting industry.',
              'https://i.pravatar.cc/150?img=32',
            ),
            _buildReviewItem(
              'Daebyun',
              4,
              'Jan 20, 2020',
              'Many desktop publishing packages and web page editors now use Lorem Ipsum.',
              'https://i.pravatar.cc/150?img=44',
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onEdit, bool showArrow = false, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 16, 12),
      child: InkWell(
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimaryColor),
            ),
            if (onEdit != null && !showArrow)
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppTheme.primaryColor, size: 20),
                onPressed: onEdit,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            if (showArrow) const Icon(Icons.chevron_right, color: AppTheme.textSecondaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: AppTheme.borderLightColor.withOpacity(0.5), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor)),
    );
  }

  Widget _buildFeeRow(String label, String value, {bool isFirst = false, bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(border: Border(bottom: isLast ? BorderSide.none : const BorderSide(color: AppTheme.borderLightColor))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondaryColor)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimaryColor)),
        ],
      ),
    );
  }

  Widget _buildExperienceCard(String title, String location, String date, String likes, String imageUrl) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => TourDetailScreen(title: title, imagePath: imageUrl, price: '\$20/hour')),
        );
      },
      child: Container(
        width: 260,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderLightColor),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: imageUrl.startsWith('http')
                ? Image.network(imageUrl, height: 140, width: double.infinity, fit: BoxFit.cover)
                : Image.asset(imageUrl, height: 140, width: double.infinity, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: AppTheme.primaryColor, size: 14),
                      const SizedBox(width: 4),
                      Text(location, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(date, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor)),
                      Row(
                        children: [
                          const Icon(Icons.favorite_border, color: AppTheme.primaryColor, size: 14),
                          const SizedBox(width: 4),
                          Text(likes, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewItem(String name, int rating, String date, String comment, String avatarUrl) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(imageUrl: avatarUrl, radius: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(date, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: List.generate(5, (index) {
                    return Icon(Icons.star, size: 14, color: index < rating ? Colors.amber : Colors.grey[300]);
                  }),
                ),
                const SizedBox(height: 8),
                Text(comment, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondaryColor, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
