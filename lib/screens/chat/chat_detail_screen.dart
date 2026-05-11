import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../theme/app_theme.dart';
import '../../services/chat_service.dart';
import '../../services/auth_service.dart';
import '../../models/message_model.dart';
import 'chat_add_friend_screen.dart';

class ChatDetailScreen extends StatefulWidget {
  final String id;
  final String name;
  final String avatarUrl;

  const ChatDetailScreen({
    super.key,
    required this.id,
    required this.name,
    required this.avatarUrl,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatService>().loadHistory(widget.id);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final bottomInset = View.of(context).viewInsets.bottom;
    if (bottomInset > 0) {
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 200), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: _MessageList(
              receiverId: widget.id,
              receiverAvatar: widget.avatarUrl,
              scrollController: _scrollController,
            ),
          ),
          ChatInput(
            receiverId: widget.id,
            onMessageSent: _scrollToBottom,
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _OptimizedAvatar(url: widget.avatarUrl, radius: 16),
                  Positioned(
                    right: -6,
                    bottom: -6,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatAddFriendScreen(roomId: widget.id),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(1),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_circle,
                          color: Colors.green,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Text(
                widget.name,
                style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 2),
          const Text(
            'Online',
            style: TextStyle(color: AppTheme.primaryColor, fontSize: 10, fontWeight: FontWeight.w500),
          ),
        ],
      ),
      centerTitle: true,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(color: AppTheme.borderLightColor, height: 1.0),
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  final String receiverId;
  final String receiverAvatar;
  final ScrollController scrollController;

  const _MessageList({
    required this.receiverId,
    required this.receiverAvatar,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final chatService = context.watch<ChatService>();
    final messages = chatService.getMessagesWith(receiverId);
    final authService = context.read<AuthService>();
    final currentUserId = authService.currentUser?.id ?? '';

    if (messages.isEmpty) {
      return const _EmptyState();
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        final bool isMe = msg.senderId == currentUserId;

        // Grouping logic (Pre-calculated for cleaner build)
        bool showHeader = index == 0;
        if (index > 0) {
          final prevMsg = messages[index - 1];
          if (msg.timestamp.difference(prevMsg.timestamp).inMinutes.abs() > 10) {
            showHeader = true;
          }
        }

        bool isLastInGroup = index == messages.length - 1;
        if (index < messages.length - 1) {
          final nextMsg = messages[index + 1];
          if (nextMsg.senderId != msg.senderId) {
            isLastInGroup = true;
          }
        }

        return MessageItem(
          msg: msg,
          isMe: isMe,
          showHeader: showHeader,
          isLastInGroup: isLastInGroup,
          avatarUrl: receiverAvatar,
        );
      },
    );
  }
}

class MessageItem extends StatelessWidget {
  final MessageModel msg;
  final bool isMe;
  final bool showHeader;
  final bool isLastInGroup;
  final String avatarUrl;

  const MessageItem({
    super.key,
    required this.msg,
    required this.isMe,
    required this.showHeader,
    required this.isLastInGroup,
    required this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLastInGroup ? 16.0 : 4.0),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (showHeader) _TimeHeader(timestamp: msg.timestamp),
          Row(
            mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isMe)
                isLastInGroup
                    ? _OptimizedAvatar(url: avatarUrl, radius: 12)
                    : const SizedBox(width: 24),
              const SizedBox(width: 8),
              _MessageBubble(msg: msg, isMe: isMe, isLastInGroup: isLastInGroup),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeHeader extends StatelessWidget {
  final DateTime timestamp;
  const _TimeHeader({required this.timestamp});

  @override
  Widget build(BuildContext context) {
    final String timeStr = DateFormat('hh:mm a').format(timestamp);
    final String dateStr = DateFormat('MMM dd, yyyy').format(timestamp);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Text(
          '$dateStr - $timeStr',
          style: TextStyle(color: Colors.grey[400], fontSize: 10, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel msg;
  final bool isMe;
  final bool isLastInGroup;

  const _MessageBubble({
    required this.msg,
    required this.isMe,
    required this.isLastInGroup,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isMe ? const Color(0xFFF7F7F9) : AppTheme.primaryColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMe ? 16 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 16),
              ),
            ),
            child: msg.type == MessageType.image
                ? _ImageContent(url: msg.mediaUrl)
                : Text(
                    msg.text,
                    style: TextStyle(
                      color: isMe ? AppTheme.textPrimaryColor : Colors.white,
                      fontSize: 14,
                    ),
                  ),
          ),
          if (isMe && isLastInGroup)
            Padding(
              padding: const EdgeInsets.only(top: 2.0),
              child: _StatusIcon(status: msg.status),
            ),
        ],
      ),
    );
  }
}

class _ImageContent extends StatelessWidget {
  final String? url;
  const _ImageContent({this.url});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CachedNetworkImage(
        imageUrl: url ?? '',
        fit: BoxFit.cover,
        // RAM Optimization: Limit decoded image size
        memCacheWidth: 400, 
        placeholder: (context, url) => const SizedBox(
          width: 200,
          height: 200,
          child: Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) => _ImageError(),
      ),
    );
  }
}

class _ImageError extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 200,
      color: Colors.grey[200],
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.broken_image, color: Colors.grey),
          SizedBox(height: 8),
          Text('Image unavailable', style: TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _OptimizedAvatar extends StatelessWidget {
  final String? url;
  final double radius;

  const _OptimizedAvatar({required this.url, required this.radius});

  @override
  Widget build(BuildContext context) {
    final double size = radius * 2;
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.grey[200],
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: url ?? '',
          fit: BoxFit.cover,
          width: size,
          height: size,
          // RAM Optimization: Decoded image size matches display size
          memCacheWidth: (size * MediaQuery.of(context).devicePixelRatio).toInt(),
          memCacheHeight: (size * MediaQuery.of(context).devicePixelRatio).toInt(),
          placeholder: (context, url) => const Center(
            child: SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          errorWidget: (context, url, error) => Icon(Icons.person, size: radius),
        ),
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  final MessageStatus status;
  const _StatusIcon({required this.status});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    switch (status) {
      case MessageStatus.sending:
        icon = Icons.access_time;
        color = Colors.grey;
        break;
      case MessageStatus.sent:
        icon = Icons.check;
        color = Colors.grey;
        break;
      case MessageStatus.delivered:
        icon = Icons.done_all;
        color = Colors.grey;
        break;
      case MessageStatus.seen:
        icon = Icons.done_all;
        color = AppTheme.primaryColor;
        break;
      case MessageStatus.error:
        icon = Icons.error_outline;
        color = Colors.red;
        break;
    }
    return Icon(icon, size: 12, color: color);
  }
}

class ChatInput extends StatefulWidget {
  final String receiverId;
  final VoidCallback onMessageSent;

  const ChatInput({
    super.key,
    required this.receiverId,
    required this.onMessageSent,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final TextEditingController _controller = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final authService = context.read<AuthService>();
    final chatService = context.read<ChatService>();
    final currentUser = authService.currentUser;

    if (currentUser != null) {
      // Check if widget.receiverId is a roomId or userId
      // For now, let's assume if we are in a room, widget.id is roomId
      final isRoom = chatService.rooms.any((r) => r['id'].toString() == widget.receiverId && r['type'] == 'group');
      
      chatService.sendMessage(
        senderId: currentUser.id,
        receiverId: isRoom ? null : widget.receiverId,
        roomId: isRoom ? widget.receiverId : null,
        text: text,
      );
      _controller.clear();
      widget.onMessageSent();
    }
  }

  Future<void> _pick() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null && mounted) {
      final chatService = context.read<ChatService>();
      final authService = context.read<AuthService>();
      final currentUser = authService.currentUser;

      if (currentUser != null) {
        final mediaUrl = await chatService.uploadMedia(image.path);
        if (mediaUrl != null && mounted) {
          final isRoom = chatService.rooms.any((r) => r['id'].toString() == widget.receiverId && r['type'] == 'group');
          
          chatService.sendMessage(
            senderId: currentUser.id,
            receiverId: isRoom ? null : widget.receiverId,
            roomId: isRoom ? widget.receiverId : null,
            text: 'Sent an image',
            mediaUrl: mediaUrl,
            type: MessageType.image,
          );
          widget.onMessageSent();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.borderLightColor)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.image_outlined, color: AppTheme.textSecondaryColor),
              onPressed: _pick,
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F7F9),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Type message',
                    hintStyle: TextStyle(color: AppTheme.textSecondaryColor, fontSize: 14),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _send,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: AppTheme.primaryColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No messages yet.\nStart the conversation!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
