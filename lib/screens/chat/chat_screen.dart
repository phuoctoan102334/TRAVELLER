import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chat_header.dart';
import '../../services/chat_service.dart';
import '../../services/auth_service.dart';
import 'chat_detail_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final authService = context.read<AuthService>();
    final chatService = context.read<ChatService>();
    
    if (authService.currentUser != null) {
      await chatService.loadRooms(userId: authService.currentUser!.id);
    }
    
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final rooms = context.watch<ChatService>().rooms;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          ChatHeader(
            title: 'Chat',
            backgroundUrl: 'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=800',
            pendingRequestsCount: 0,
            onRefresh: _loadData,
          ),
          Expanded(
            child: Container(
              transform: Matrix4.translationValues(0.0, -20.0, 0.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const _SearchBar(),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _isLoading 
                      ? const Center(child: CircularProgressIndicator())
                      : rooms.isEmpty
                        ? _buildEmptyState()
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: AppTheme.chatPadding, vertical: 8),
                            itemCount: rooms.length,
                            separatorBuilder: (context, index) => const Divider(color: AppTheme.borderLightColor),
                            itemBuilder: (context, index) {
                              final room = rooms[index];
                              return _ChatListItem(room: room);
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'No conversations yet.\nStart chatting with friends!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondaryColor),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.chatPadding),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppTheme.chatInputBg,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const TextField(
          decoration: InputDecoration(
            hintText: 'Search Chat',
            hintStyle: TextStyle(color: AppTheme.textSecondaryColor),
            prefixIcon: Icon(Icons.search, color: AppTheme.textSecondaryColor),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ),
    );
  }
}

class _ChatListItem extends StatelessWidget {
  final Map<String, dynamic> room;
  const _ChatListItem({required this.room});

  @override
  Widget build(BuildContext context) {
    final isGroup = room['type'] == 'group';
    
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: isGroup ? AppTheme.primaryColor.withOpacity(0.1) : Colors.grey[200],
        backgroundImage: (room['avatarUrl'] != null && room['avatarUrl'].isNotEmpty)
            ? (room['avatarUrl'].startsWith('http') 
                ? NetworkImage(room['avatarUrl']) as ImageProvider
                : AssetImage(room['avatarUrl']))
            : null,
        child: (room['avatarUrl'] == null || room['avatarUrl'].isEmpty)
            ? Icon(isGroup ? Icons.group : Icons.person, color: AppTheme.primaryColor)
            : null,
      ),
      title: Text(
        room['name'] ?? 'Group Chat',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      subtitle: Text(
        room['lastMessage'] ?? 'Tap to start chat',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: room['lastMessage'] != null ? AppTheme.textPrimaryColor.withOpacity(0.7) : AppTheme.textSecondaryColor,
          fontSize: 14,
        ),
      ),
      trailing: room['lastTime'] != null 
        ? Text(
            _formatTime(room['lastTime']),
            style: const TextStyle(color: AppTheme.textSecondaryColor, fontSize: 12),
          )
        : null,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailScreen(
              id: room['id'].toString(),
              name: room['name'] ?? 'Group Chat',
              avatarUrl: room['avatarUrl'] ?? '',
            ),
          ),
        );
      },
    );
  }

  String _formatTime(dynamic timestamp) {
    if (timestamp == null) return '';
    try {
      final date = DateTime.parse(timestamp.toString());
      final now = DateTime.now();
      if (now.difference(date).inDays == 0) {
        return "${date.hour}:${date.minute.toString().padLeft(2, '0')}";
      }
      return "${date.day}/${date.month}";
    } catch (e) {
      return '';
    }
  }
}
