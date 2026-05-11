import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../repositories/friend_repository.dart';
import '../../services/auth_service.dart';
import '../../core/di/service_locator.dart';
import '../../widgets/app_avatar.dart';

class FriendSearchScreen extends StatefulWidget {
  const FriendSearchScreen({super.key});

  @override
  State<FriendSearchScreen> createState() => _FriendSearchScreenState();
}

class _FriendSearchScreenState extends State<FriendSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FriendRepository _friendRepository = getIt<FriendRepository>();
  
  Map<String, dynamic>? _foundUser;
  bool _isLoading = false;

  Future<void> _handleSearch() async {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return;

    setState(() => _isLoading = true);
    final currentUserId = context.read<AuthService>().currentUser?.id ?? '';
    
    final user = await _friendRepository.searchUser(query, currentUserId);
    
    setState(() {
      _foundUser = user;
      _isLoading = false;
    });

    if (user == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No user found or connection error. Please check your network.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _sendRequest() async {
    if (_foundUser == null) return;
    
    final currentUserId = context.read<AuthService>().currentUser?.id ?? '';
    final success = await _friendRepository.sendFriendRequest(currentUserId, _foundUser!['id'].toString());
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Friend request sent!')),
      );
      _handleSearch(); // Refresh state
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Add Friend', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Search Input
            Container(
              decoration: BoxDecoration(
                color: AppTheme.chatInputBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by Name, Email or Phone',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.send, color: AppTheme.primaryColor),
                    onPressed: _handleSearch,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                onSubmitted: (_) => _handleSearch(),
              ),
            ),
            const SizedBox(height: 32),
            
            if (_isLoading)
              const CircularProgressIndicator()
            else if (_foundUser != null)
              _buildUserCard()
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard() {
    final status = _foundUser!['friendshipStatus'];
    final isActionUser = _foundUser!['isActionUser'] ?? false;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLightColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          AppAvatar(
            imageUrl: _foundUser!['avatar_url'],
            radius: 40,
          ),
          const SizedBox(height: 16),
          Text(
            _foundUser!['full_name'] ?? 'No Name',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            _foundUser!['email'] ?? '',
            style: const TextStyle(color: AppTheme.textSecondaryColor, fontSize: 14),
          ),
          if (_foundUser!['phone'] != null)
            Text(
              _foundUser!['phone'],
              style: const TextStyle(color: AppTheme.textSecondaryColor, fontSize: 14),
            ),
          const SizedBox(height: 24),
          _buildActionButton(status, isActionUser),
        ],
      ),
    );
  }

  Widget _buildActionButton(String status, bool isActionUser) {
    if (status == 'self') {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'THIS IS YOU',
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        ),
      );
    }
    if (status == 'none') {
      return ElevatedButton(
        onPressed: _sendRequest,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 48),
          backgroundColor: AppTheme.primaryColor,
        ),
        child: const Text('SEND FRIEND REQUEST'),
      );
    } else if (status == 'pending') {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          isActionUser ? 'REQUEST PENDING' : 'WANTS TO BE YOUR FRIEND',
          style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
        ),
      );
    } else if (status == 'accepted') {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'ALREADY FRIENDS',
          style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
