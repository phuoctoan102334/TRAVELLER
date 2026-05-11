import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../theme/app_theme.dart';
import '../../services/chat_service.dart';
import '../../services/auth_service.dart';
import '../../repositories/friend_repository.dart';
import '../../core/di/service_locator.dart';

class ChatAddFriendScreen extends StatefulWidget {
  final String roomId;
  const ChatAddFriendScreen({super.key, required this.roomId});

  @override
  State<ChatAddFriendScreen> createState() => _ChatAddFriendScreenState();
}

class _ChatAddFriendScreenState extends State<ChatAddFriendScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _groupNameController = TextEditingController();
  final FriendRepository _friendRepository = getIt<FriendRepository>();
  
  List<Map<String, dynamic>> _friends = [];
  List<Map<String, dynamic>> _filteredFriends = [];
  final List<Map<String, dynamic>> _selectedFriends = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFriends();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _groupNameController.dispose();
    super.dispose();
  }

  Future<void> _loadFriends() async {
    final currentUserId = context.read<AuthService>().currentUser?.id;
    if (currentUserId != null) {
      final friends = await _friendRepository.getFriends(currentUserId.toString());
      if (mounted) {
        setState(() {
          _friends = friends;
          _filteredFriends = friends;
          _isLoading = false;
        });
      }
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredFriends = _friends.where((f) {
        final name = (f['full_name'] ?? '').toLowerCase();
        final email = (f['email'] ?? '').toLowerCase();
        return name.contains(query) || email.contains(query);
      }).toList();
    });
  }

  void _toggleSelection(Map<String, dynamic> friend) {
    setState(() {
      final index = _selectedFriends.indexWhere((f) => f['id'] == friend['id']);
      if (index != -1) {
        _selectedFriends.removeAt(index);
      } else {
        _selectedFriends.add(friend);
      }
    });
  }

  void _onDone() {
    if (_selectedFriends.isEmpty) return;

    final userIds = _selectedFriends.map((f) => f['id'].toString()).toList();
    final groupName = _groupNameController.text.trim();

    if (groupName.isNotEmpty) {
      context.read<ChatService>().createGroup(
            name: groupName,
            memberIds: userIds,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Group "$groupName" created')),
      );
    } else {
      context.read<ChatService>().addMembersToGroup(
            roomId: widget.roomId,
            userIds: userIds,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added ${_selectedFriends.length} members to group')),
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add Member',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _selectedFriends.isNotEmpty ? _onDone : null,
            child: Text(
              'DONE',
              style: TextStyle(
                color: _selectedFriends.isNotEmpty ? AppTheme.primaryColor : Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildGroupNameInput(),
          _buildSearchBar(),
          if (_selectedFriends.isNotEmpty) _buildSelectedList(),
          const Divider(height: 1, color: AppTheme.borderLightColor),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredFriends.isEmpty
                    ? _buildEmptyState()
                    : _buildFriendsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupNameInput() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: TextField(
        controller: _groupNameController,
        decoration: InputDecoration(
          hintText: 'Group Name (Optional - to create new group)',
          hintStyle: const TextStyle(fontSize: 14),
          prefixIcon: const Icon(Icons.group_add, color: AppTheme.primaryColor),
          filled: true,
          fillColor: AppTheme.primaryColor.withOpacity(0.05),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.chatInputBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Search friends...',
            prefixIcon: Icon(Icons.search, color: AppTheme.textSecondaryColor),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedList() {
    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _selectedFriends.length,
        itemBuilder: (context, index) {
          final friend = _selectedFriends[index];
          return Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Stack(
              children: [
                Column(
                  children: [
                    _buildOptimizedAvatar(friend['avatar_url'], radius: 24),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 50,
                      child: Text(
                        friend['full_name']?.split(' ').first ?? '',
                        style: const TextStyle(fontSize: 10),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () => _toggleSelection(friend),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.grey,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, size: 10, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFriendsList() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _filteredFriends.length,
      separatorBuilder: (context, index) => const Divider(indent: 72, height: 1, color: AppTheme.borderLightColor),
      itemBuilder: (context, index) {
        final friend = _filteredFriends[index];
        final isSelected = _selectedFriends.any((f) => f['id'] == friend['id']);

        return ListTile(
          onTap: () => _toggleSelection(friend),
          leading: _buildOptimizedAvatar(friend['avatar_url'], radius: 24),
          title: Text(
            friend['full_name'] ?? 'No Name',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            friend['email'] ?? '',
            style: const TextStyle(color: AppTheme.textSecondaryColor, fontSize: 12),
          ),
          trailing: Icon(
            isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isSelected ? AppTheme.primaryColor : Colors.grey[300],
          ),
        );
      },
    );
  }

  Widget _buildOptimizedAvatar(String? url, {required double radius}) {
    final double size = radius * 2;
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.grey[100],
      child: ClipOval(
        child: (url != null && url.isNotEmpty)
            ? (url.startsWith('http')
                ? CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    width: size,
                    height: size,
                    memCacheWidth: (size * MediaQuery.of(context).devicePixelRatio).toInt(),
                    memCacheHeight: (size * MediaQuery.of(context).devicePixelRatio).toInt(),
                    placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2),
                    errorWidget: (context, url, error) => Icon(Icons.person, size: radius, color: Colors.grey),
                  )
                : Image.asset(
                    url,
                    fit: BoxFit.cover,
                    width: size,
                    height: size,
                    errorBuilder: (context, error, stackTrace) => Icon(Icons.person, size: radius, color: Colors.grey),
                  ))
            : Icon(Icons.person, size: radius, color: Colors.grey),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64, color: Colors.grey[200]),
          const SizedBox(height: 16),
          const Text(
            'No friends found',
            style: TextStyle(color: AppTheme.textSecondaryColor),
          ),
        ],
      ),
    );
  }
}
