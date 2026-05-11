enum MessageStatus { sending, sent, delivered, seen, error }

enum MessageType { text, image, audio, file }

class MessageModel {
  final String id;
  final int? roomId;
  final String senderId;
  final String? senderName;
  final String? receiverId;
  final String text;
  final String? mediaUrl;
  final MessageType type;
  final DateTime timestamp;
  final MessageStatus status;

  MessageModel({
    required this.id,
    this.roomId,
    required this.senderId,
    this.senderName,
    this.receiverId,
    required this.text,
    this.mediaUrl,
    this.type = MessageType.text,
    required this.timestamp,
    this.status = MessageStatus.sent,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roomId': roomId,
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'text': text,
      'mediaUrl': mediaUrl,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
      'status': status.name,
    };
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'].toString(),
      roomId: json['roomId'] != null ? int.tryParse(json['roomId'].toString()) : null,
      senderId: json['senderId'].toString(),
      senderName: json['senderName'],
      receiverId: json['receiverId']?.toString(),
      text: json['text'] ?? '',
      mediaUrl: json['mediaUrl'],
      type: MessageType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => MessageType.text,
      ),
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp'].toString()) : DateTime.now(),
      status: MessageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => MessageStatus.sent,
      ),
    );
  }

  MessageModel copyWith({
    String? id,
    int? roomId,
    String? senderId,
    String? senderName,
    String? receiverId,
    String? text,
    String? mediaUrl,
    MessageType? type,
    DateTime? timestamp,
    MessageStatus? status,
  }) {
    return MessageModel(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      receiverId: receiverId ?? this.receiverId,
      text: text ?? this.text,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
    );
  }
}
