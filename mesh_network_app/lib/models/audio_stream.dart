/// Audio stream model for music casting and walkie-talkie
class AudioStream {
  final String id;
  final String channelId;
  final String broadcasterId;
  final String broadcasterName;
  final AudioStreamType type;
  final String? trackName;
  final String? artist;
  final DateTime startedAt;
  final bool isActive;
  final int listeners;

  AudioStream({
    required this.id,
    required this.channelId,
    required this.broadcasterId,
    required this.broadcasterName,
    this.type = AudioStreamType.music,
    this.trackName,
    this.artist,
    required this.startedAt,
    this.isActive = true,
    this.listeners = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'channelId': channelId,
      'broadcasterId': broadcasterId,
      'broadcasterName': broadcasterName,
      'type': type.toString().split('.').last,
      'trackName': trackName,
      'artist': artist,
      'startedAt': startedAt.toIso8601String(),
      'isActive': isActive,
      'listeners': listeners,
    };
  }

  factory AudioStream.fromJson(Map<String, dynamic> json) {
    return AudioStream(
      id: json['id'],
      channelId: json['channelId'],
      broadcasterId: json['broadcasterId'],
      broadcasterName: json['broadcasterName'],
      type: AudioStreamType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => AudioStreamType.music,
      ),
      trackName: json['trackName'],
      artist: json['artist'],
      startedAt: DateTime.parse(json['startedAt']),
      isActive: json['isActive'] ?? true,
      listeners: json['listeners'] ?? 0,
    );
  }
}

enum AudioStreamType {
  music,         // Music streaming from apps
  walkieTalkie,  // Push-to-talk voice
  broadcast,     // General audio broadcast
}

/// Network status for mesh connectivity
enum MeshStatus {
  disconnected,
  searching,
  connected,
  gateway,     // This device is providing internet
  extender,    // This device is repeating signal
  isolated,    // No peers found
}

/// Device role in the mesh network
enum DeviceRole {
  node,        // Regular participant
  gateway,     // Provides internet access
  extender,    // Repeats/extends network
  coordinator, // Channel creator/admin
}
