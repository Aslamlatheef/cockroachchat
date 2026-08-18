import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/message.dart';

/// Channel service for managing chat channels and messages
class ChannelService extends ChangeNotifier {
  static final ChannelService _instance = ChannelService._internal();
  factory ChannelService() => _instance;
  ChannelService._internal();

  final Uuid _uuid = const Uuid();
  
  List<Channel> _channels = [];
  Map<String, List<ChatMessage>> _messages = {}; // channelId -> messages
  String? _currentChannelId;

  // Getters
  List<Channel> get channels => _channels;
  String? get currentChannelId => _currentChannelId;
  List<ChatMessage> get currentMessages {
    if (_currentChannelId == null) return [];
    return _messages[_currentChannelId] ?? [];
  }

  /// Initialize channel service
  Future<void> initialize() async {
    try {
      await _loadFromStorage();
      debugPrint('Channel service initialized with ${_channels.length} channels');
    } catch (e) {
      debugPrint('Channel initialization error: $e');
    }
  }

  /// Create a new channel
  Future<Channel> createChannel({
    required String name,
    String description = '',
    required String creatorId,
    ChannelType type = ChannelType.public,
    bool isPrivate = false,
  }) async {
    try {
      final channel = Channel(
        id: _uuid.v4(),
        name: name,
        description: description,
        creatorId: creatorId,
        type: type,
        createdAt: DateTime.now(),
        memberIds: [creatorId],
        isPrivate: isPrivate,
      );

      _channels.add(channel);
      _messages[channel.id] = [];
      
      await _saveToStorage();
      notifyListeners();
      
      debugPrint('Channel created: ${channel.name}');
      return channel;
    } catch (e) {
      debugPrint('Create channel error: $e');
      rethrow;
    }
  }

  /// Join an existing channel
  Future<bool> joinChannel(String channelId, String userId) async {
    try {
      final channelIndex = _channels.indexWhere((c) => c.id == channelId);
      if (channelIndex == -1) {
        debugPrint('Channel not found: $channelId');
        return false;
      }

      final channel = _channels[channelIndex];
      if (!channel.memberIds.contains(userId)) {
        final updatedChannel = Channel(
          id: channel.id,
          name: channel.name,
          description: channel.description,
          creatorId: channel.creatorId,
          type: channel.type,
          createdAt: channel.createdAt,
          memberIds: [...channel.memberIds, userId],
          isPrivate: channel.isPrivate,
        );
        _channels[channelIndex] = updatedChannel;
        await _saveToStorage();
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Join channel error: $e');
      return false;
    }
  }

  /// Leave a channel
  Future<bool> leaveChannel(String channelId, String userId) async {
    try {
      final channelIndex = _channels.indexWhere((c) => c.id == channelId);
      if (channelIndex == -1) return false;

      final channel = _channels[channelIndex];
      if (channel.creatorId == userId) {
        debugPrint('Creator cannot leave without transferring ownership');
        return false;
      }

      final updatedChannel = Channel(
        id: channel.id,
        name: channel.name,
        description: channel.description,
        creatorId: channel.creatorId,
        type: channel.type,
        createdAt: channel.createdAt,
        memberIds: channel.memberIds.where((id) => id != userId).toList(),
        isPrivate: channel.isPrivate,
      );
      _channels[channelIndex] = updatedChannel;
      
      await _saveToStorage();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Leave channel error: $e');
      return false;
    }
  }

  /// Send a message to a channel
  Future<ChatMessage> sendMessage({
    required String channelId,
    required String senderId,
    required String senderName,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    try {
      final message = ChatMessage(
        id: _uuid.v4(),
        channelId: channelId,
        senderId: senderId,
        senderName: senderName,
        content: content,
        type: type,
        timestamp: DateTime.now(),
        isDelivered: true,
        deliveredTo: [],
      );

      if (!_messages.containsKey(channelId)) {
        _messages[channelId] = [];
      }
      _messages[channelId]!.add(message);

      // Save to storage (in production, limit history size)
      await _saveToStorage();
      notifyListeners();

      debugPrint('Message sent to channel $channelId');
      return message;
    } catch (e) {
      debugPrint('Send message error: $e');
      rethrow;
    }
  }

  /// Set current active channel
  void setCurrentChannel(String? channelId) {
    _currentChannelId = channelId;
    notifyListeners();
  }

  /// Get messages for a specific channel
  List<ChatMessage> getMessagesForChannel(String channelId) {
    return _messages[channelId] ?? [];
  }

  /// Delete a channel (creator only)
  Future<bool> deleteChannel(String channelId, String userId) async {
    try {
      final channelIndex = _channels.indexWhere((c) => c.id == channelId);
      if (channelIndex == -1) return false;

      final channel = _channels[channelIndex];
      if (channel.creatorId != userId) {
        debugPrint('Only creator can delete channel');
        return false;
      }

      _channels.removeAt(channelIndex);
      _messages.remove(channelId);
      
      if (_currentChannelId == channelId) {
        _currentChannelId = null;
      }

      await _saveToStorage();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Delete channel error: $e');
      return false;
    }
  }

  /// Load channels and messages from storage
  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final channelsJson = prefs.getStringList('channels') ?? [];
      _channels = channelsJson
          .map((json) => Channel.fromJson(jsonDecode(json)))
          .toList();

      // Load messages for each channel
      for (var channel in _channels) {
        final messagesJson = prefs.getStringList('messages_${channel.id}') ?? [];
        _messages[channel.id] = messagesJson
            .map((json) => ChatMessage.fromJson(jsonDecode(json)))
            .toList();
      }
    } catch (e) {
      debugPrint('Load from storage error: $e');
    }
  }

  /// Save channels and messages to storage
  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final channelsJson = _channels
          .map((channel) => jsonEncode(channel.toJson()))
          .toList();
      await prefs.setStringList('channels', channelsJson);

      // Save messages for each channel
      for (var entry in _messages.entries) {
        final messagesJson = entry.value
            .map((msg) => jsonEncode(msg.toJson()))
            .toList();
        await prefs.setStringList('messages_${entry.key}', messagesJson);
      }
    } catch (e) {
      debugPrint('Save to storage error: $e');
    }
  }

  /// Clear all data (for testing or reset)
  Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      _channels.clear();
      _messages.clear();
      _currentChannelId = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Clear all error: $e');
    }
  }
}
