import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';
import '../models/audio_stream.dart';

/// Audio service for walkie-talkie and music casting
/// 
/// Handles audio recording, streaming, and playback over the mesh network
class AudioService extends ChangeNotifier {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  
  bool _isRecording = false;
  bool _isPlaying = false;
  bool _isBroadcasting = false;
  AudioStreamType _currentType = AudioStreamType.walkieTalkie;
  AudioStream? _activeStream;
  
  // Streaming configuration
  final int _sampleRate = 16000;
  final int _bitRate = 64000;
  final String _host = '255.255.255.255'; // Broadcast address
  final int _audioPort = 8081;
  
  RawSocket? _broadcastSocket;
  StreamSubscription? _audioSubscription;

  // Getters
  bool get isRecording => _isRecording;
  bool get isPlaying => _isPlaying;
  bool get isBroadcasting => _isBroadcasting;
  AudioStreamType get currentType => _currentType;
  AudioStream? get activeStream => _activeStream;

  /// Initialize audio service
  Future<void> initialize() async {
    try {
      // Request audio session
      await _player.setAudioSession(await AudioSession.instance);
      
      // Configure player
      await _player.setVolume(1.0);
      
      debugPrint('Audio service initialized');
    } catch (e) {
      debugPrint('Audio initialization error: $e');
    }
  }

  /// Start walkie-talkie recording and streaming
  Future<bool> startWalkieTalkie() async {
    try {
      if (!await _recorder.hasPermission()) {
        debugPrint('Microphone permission denied');
        return false;
      }

      _isRecording = true;
      _currentType = AudioStreamType.walkieTalkie;
      notifyListeners();

      // Start recording
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 64000,
          sampleRate: 16000,
        ),
      );

      // Create broadcast stream
      await _startBroadcastStream();

      debugPrint('Walkie-talkie started');
      return true;
    } catch (e) {
      debugPrint('Start walkie-talkie error: $e');
      _isRecording = false;
      notifyListeners();
      return false;
    }
  }

  /// Stop walkie-talkie
  Future<void> stopWalkieTalkie() async {
    try {
      if (_isRecording) {
        // Stop recording
        final path = await _recorder.stop();
        debugPrint('Recording saved: $path');
        
        _isRecording = false;
        
        // Stop broadcasting
        await _stopBroadcastStream();
        
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Stop walkie-talkie error: $e');
    }
  }

  /// Start music broadcasting
  Future<bool> startMusicBroadcast({
    required String channelId,
    String? trackName,
    String? artist,
  }) async {
    try {
      _isBroadcasting = true;
      _currentType = AudioStreamType.music;
      
      // Create audio stream metadata
      _activeStream = AudioStream(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        channelId: channelId,
        broadcasterId: '', // Set from mesh service
        broadcasterName: '', // Set from user profile
        type: AudioStreamType.music,
        trackName: trackName,
        artist: artist,
        startedAt: DateTime.now(),
        isActive: true,
      );
      
      notifyListeners();
      
      // Start broadcast stream
      await _startBroadcastStream();
      
      debugPrint('Music broadcast started');
      return true;
    } catch (e) {
      debugPrint('Start music broadcast error: $e');
      _isBroadcasting = false;
      notifyListeners();
      return false;
    }
  }

  /// Stop music broadcasting
  Future<void> stopMusicBroadcast() async {
    try {
      if (_isBroadcasting) {
        await _stopBroadcastStream();
        
        if (_activeStream != null) {
          _activeStream = _activeStream!.copyWith(isActive: false);
        }
        
        _isBroadcasting = false;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Stop music broadcast error: $e');
    }
  }

  /// Join an audio stream (listener mode)
  Future<bool> joinAudioStream(String streamId, String broadcasterAddress) async {
    try {
      // Connect to broadcaster's audio stream
      // In production, use UDP multicast or TCP connection
      
      debugPrint('Joining audio stream: $streamId from $broadcasterAddress');
      
      // For now, just prepare player
      await _player.stop();
      
      return true;
    } catch (e) {
      debugPrint('Join audio stream error: $e');
      return false;
    }
  }

  /// Leave current audio stream
  Future<void> leaveAudioStream() async {
    try {
      await _player.stop();
      debugPrint('Left audio stream');
    } catch (e) {
      debugPrint('Leave audio stream error: $e');
    }
  }

  /// Play audio from path or URL
  Future<void> playAudio(String source) async {
    try {
      if (source.startsWith('http')) {
        await _player.setUrl(source);
      } else {
        await _player.setFilePath(source);
      }
      
      await _player.play();
      _isPlaying = true;
      notifyListeners();
      
      _player.playerStateStream.listen((state) {
        _isPlaying = state.playing;
        notifyListeners();
      });
    } catch (e) {
      debugPrint('Play audio error: $e');
    }
  }

  /// Pause audio playback
  Future<void> pauseAudio() async {
    await _player.pause();
  }

  /// Resume audio playback
  Future<void> resumeAudio() async {
    await _player.play();
  }

  /// Stop audio playback
  Future<void> stopAudio() async {
    await _player.stop();
    _isPlaying = false;
    notifyListeners();
  }

  /// Start broadcast UDP socket for audio streaming
  Future<void> _startBroadcastStream() async {
    try {
      // Create UDP socket for broadcasting
      _broadcastSocket = await RawSocket.connect(
        InternetAddress(_host),
        _audioPort,
      );
      
      debugPrint('Broadcast stream started on $_host:$_audioPort');
    } catch (e) {
      debugPrint('Start broadcast stream error: $e');
    }
  }

  /// Stop broadcast stream
  Future<void> _stopBroadcastStream() async {
    try {
      await _broadcastSocket?.close();
      _broadcastSocket = null;
      debugPrint('Broadcast stream stopped');
    } catch (e) {
      debugPrint('Stop broadcast stream error: $e');
    }
  }

  /// Send audio data over the network
  Future<void> sendAudioData(List<int> data) async {
    try {
      if (_broadcastSocket != null) {
        _broadcastSocket!.write(data);
      }
    } catch (e) {
      debugPrint('Send audio data error: $e');
    }
  }

  @override
  void dispose() {
    stopWalkieTalkie();
    stopMusicBroadcast();
    _player.dispose();
    super.dispose();
  }
}

// Extension for AudioStream copyWith
extension on AudioStream {
  AudioStream copyWith({
    String? id,
    String? channelId,
    String? broadcasterId,
    String? broadcasterName,
    AudioStreamType? type,
    String? trackName,
    String? artist,
    DateTime? startedAt,
    bool? isActive,
    int? listeners,
  }) {
    return AudioStream(
      id: id ?? this.id,
      channelId: channelId ?? this.channelId,
      broadcasterId: broadcasterId ?? this.broadcasterId,
      broadcasterName: broadcasterName ?? this.broadcasterName,
      type: type ?? this.type,
      trackName: trackName ?? this.trackName,
      artist: artist ?? this.artist,
      startedAt: startedAt ?? this.startedAt,
      isActive: isActive ?? this.isActive,
      listeners: listeners ?? this.listeners,
    );
  }
}
