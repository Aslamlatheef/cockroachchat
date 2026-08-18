/// Message model for chat communication
class ChatMessage {
  final String id;
  final String channelId;
  final String senderId;
  final String senderName;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final bool isDelivered;
  final List<String> deliveredTo;

  ChatMessage({
    required this.id,
    required this.channelId,
    required this.senderId,
    required this.senderName,
    required this.content,
    this.type = MessageType.text,
    required this.timestamp,
    this.isDelivered = false,
    this.deliveredTo = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'channelId': channelId,
      'senderId': senderId,
      'senderName': senderName,
      'content': content,
      'type': type.toString().split('.').last,
      'timestamp': timestamp.toIso8601String(),
      'isDelivered': isDelivered,
      'deliveredTo': deliveredTo,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      channelId: json['channelId'],
      senderId: json['senderId'],
      senderName: json['senderName'],
      content: json['content'],
      type: MessageType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => MessageType.text,
      ),
      timestamp: DateTime.parse(json['timestamp']),
      isDelivered: json['isDelivered'] ?? false,
      deliveredTo: List<String>.from(json['deliveredTo'] ?? []),
    );
  }
}

enum MessageType {
  text,
  audio,
  system,
  location,
}

/// Channel model for organizing conversations
class Channel {
  final String id;
  final String name;
  final String description;
  final String creatorId;
  final ChannelType type;
  final DateTime createdAt;
  final List<String> memberIds;
  final bool isPrivate;

  Channel({
    required this.id,
    required this.name,
    this.description = '',
    required this.creatorId,
    this.type = ChannelType.public,
    required this.createdAt,
    this.memberIds = const [],
    this.isPrivate = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'creatorId': creatorId,
      'type': type.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'memberIds': memberIds,
      'isPrivate': isPrivate,
    };
  }

  factory Channel.fromJson(Map<String, dynamic> json) {
    return Channel(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      creatorId: json['creatorId'],
      type: ChannelType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => ChannelType.public,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      memberIds: List<String>.from(json['memberIds'] ?? []),
      isPrivate: json['isPrivate'] ?? false,
    );
  }
}

enum ChannelType {
  public,
  private,
  direct,
}
