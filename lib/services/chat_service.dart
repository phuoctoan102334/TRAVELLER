import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../models/message_model.dart';
import '../repositories/chat_repository.dart';
import '../core/constants/api_constants.dart';

class ChatService extends ChangeNotifier {
  final ChatRepository _repository;
  IO.Socket? _socket;
  
  final Map<String, List<MessageModel>> _messages = {};
  List<Map<String, dynamic>> _rooms = [];
  String? _currentUserId;
  
  ChatService(this._repository);

  List<Map<String, dynamic>> get rooms => _rooms;

  // Khởi tạo Socket connection
  void init(String userId) {
    if (_socket != null && _currentUserId == userId) return;
    
    _currentUserId = userId;
    
    _socket = IO.io(ApiConstants.baseUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    _socket!.connect();

    _socket!.onConnect((_) {
      debugPrint('Connected to Socket.io server');
      _socket!.emit('join', userId);
      loadRooms(); // Load rooms on connect
    });

    _socket!.on('receive_message', (data) {
      final senderId = data['senderId']?.toString();
      // Chặn tin nhắn trùng lặp: Nếu là chính mình gửi thì không thêm vào danh sách lần nữa
      // vì đã có logic sendMessage xử lý hiển thị Optimistic và update từ message_sent
      if (senderId == _currentUserId) return;

      final message = MessageModel.fromJson({
        ...data,
        'timestamp': data['timestamp'] ?? DateTime.now().toIso8601String(),
        'status': 'sent',
      });
      _addMessage(message.roomId?.toString() ?? message.senderId, message);
      loadRooms(); // Refresh room list to show last message
    });

    _socket!.on('message_sent', (data) {
      final tempId = data['tempId'];
      final targetId = (data['roomId'] ?? data['receiverId']).toString();
      _updateMessageAfterSent(targetId, tempId, data);
      loadRooms();
    });

    _socket!.on('group_created', (data) {
      debugPrint('New group created: ${data['name']}');
      loadRooms();
    });

    _socket!.on('added_to_group', (data) {
      debugPrint('Added to new group: ${data['roomId']}');
      loadRooms();
    });

    _socket!.on('group_renamed', (data) {
      debugPrint('Group renamed: ${data['newName']}');
      loadRooms();
    });

    _socket!.onDisconnect((_) => debugPrint('Disconnected from Socket.io'));
  }

  // Tải danh sách phòng chat
  Future<void> loadRooms({String? userId}) async {
    final targetId = userId ?? _currentUserId;
    if (targetId == null) return;
    
    try {
      final rooms = await _repository.getRooms(targetId);
      _rooms = rooms;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading rooms: $e');
    }
  }

  List<MessageModel> getMessagesWith(String id) {
    return _messages[id] ?? [];
  }

  // Tải lịch sử thông qua Repository
  Future<void> loadHistory(String id) async {
    if (_currentUserId == null) return;
    try {
      // Note: Repository getChatHistory might need update for room_id
      final history = await _repository.getChatHistory(_currentUserId!, id);
      _messages[id] = history;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading chat history: $e');
    }
  }

  // Thêm thành viên vào nhóm chat
  void addMembersToGroup({
    required String roomId,
    required List<String> userIds,
  }) {
    if (_socket != null && _socket!.connected) {
      _socket!.emit('add_group_members', {
        'roomId': roomId,
        'userIds': userIds,
      });
    }
  }

  // Tạo nhóm chat mới
  void createGroup({
    required String name,
    required List<String> memberIds,
  }) {
    if (_socket != null && _socket!.connected) {
      _socket!.emit('create_group', {
        'name': name,
        'memberIds': memberIds,
        'creatorId': _currentUserId,
      });
    }
  }

  // Đổi tên nhóm chat
  void renameGroup({
    required String roomId,
    required String newName,
  }) {
    if (_socket != null && _socket!.connected) {
      _socket!.emit('rename_group', {
        'roomId': roomId,
        'newName': newName,
      });
    }
  }

  // Upload media thông qua Repository
  Future<String?> uploadMedia(String filePath) async {
    return await _repository.uploadMedia(filePath);
  }

  Future<void> sendMessage({
    required String senderId,
    String? receiverId,
    String? roomId,
    required String text,
    String? mediaUrl,
    MessageType type = MessageType.text,
  }) async {
    final tempId = DateTime.now().millisecondsSinceEpoch.toString();
    final targetId = (roomId ?? receiverId).toString();
    
    final newMessage = MessageModel(
      id: tempId,
      roomId: roomId != null ? int.tryParse(roomId) : null,
      senderId: senderId,
      receiverId: receiverId,
      text: text,
      mediaUrl: mediaUrl,
      type: type,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
    );

    _addMessage(targetId, newMessage);

    if (_socket != null && _socket!.connected) {
      _socket!.emit('send_message', {
        'senderId': senderId,
        'receiverId': receiverId,
        'roomId': roomId,
        'text': text,
        'mediaUrl': mediaUrl,
        'type': type.name,
        'tempId': tempId,
      });
    } else {
      _updateMessageStatus(targetId, tempId, MessageStatus.error);
    }
  }

  void _addMessage(String userId, MessageModel message) {
    if (!_messages.containsKey(userId)) {
      _messages[userId] = [];
    }
    final exists = _messages[userId]!.any((m) => m.id == message.id);
    if (!exists) {
      _messages[userId]!.add(message);
      notifyListeners();
    }
  }

  void _updateMessageAfterSent(String userId, String tempId, Map<String, dynamic> serverData) {
    final list = _messages[userId];
    if (list != null) {
      final index = list.indexWhere((m) => m.id == tempId);
      if (index != -1) {
        list[index] = MessageModel.fromJson({
          ...serverData,
          'status': 'sent',
        });
        notifyListeners();
      }
    }
  }

  void _updateMessageStatus(String userId, String messageId, MessageStatus status) {
    final list = _messages[userId];
    if (list != null) {
      final index = list.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        list[index] = list[index].copyWith(status: status);
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _socket?.dispose();
    super.dispose();
  }
}
