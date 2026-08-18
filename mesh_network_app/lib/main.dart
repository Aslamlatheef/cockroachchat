import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/mesh_network_service.dart';
import '../services/channel_service.dart';
import '../services/audio_service.dart';
import '../models/audio_stream.dart';
import 'home_screen.dart';

/// Main app provider that coordinates all services
class AppProvider extends ChangeNotifier {
  final MeshNetworkService _meshService = MeshNetworkService();
  final ChannelService _channelService = ChannelService();
  final AudioService _audioService = AudioService();

  bool _isInitialized = false;
  String? _userName;
  String? _userId;

  // Getters
  MeshNetworkService get meshService => _meshService;
  ChannelService get channelService => _channelService;
  AudioService get audioService => _audioService;
  bool get isInitialized => _isInitialized;
  String? get userName => _userName;
  String? get userId => _userId;
  bool get isConnected => _meshService.isConnected;
  MeshStatus get meshStatus => _meshService.status;

  /// Initialize all services
  Future<void> initialize() async {
    try {
      await _meshService.initialize();
      await _channelService.initialize();
      await _audioService.initialize();
      
      // Generate user ID from device ID
      _userId = _meshService.deviceId;
      _userName = 'User_${_userId?.substring(0, 6) ?? 'Unknown'}';
      
      _isInitialized = true;
      notifyListeners();
      
      debugPrint('App initialized successfully');
    } catch (e) {
      debugPrint('App initialization error: $e');
      rethrow;
    }
  }

  /// Set user name
  void setUserName(String name) {
    _userName = name;
    notifyListeners();
  }

  /// Create a new mesh network
  Future<bool> createNetwork(String networkName) async {
    try {
      final success = await _meshService.createNetwork(networkName);
      if (success) {
        // Create default channel
        await _channelService.createChannel(
          name: 'general',
          description: 'General discussion for $networkName',
          creatorId: _userId!,
        );
      }
      return success;
    } catch (e) {
      debugPrint('Create network error: $e');
      return false;
    }
  }

  /// Join an existing mesh network
  Future<bool> joinNetwork(String networkName, String password) async {
    try {
      return await _meshService.joinNetwork(networkName, password);
    } catch (e) {
      debugPrint('Join network error: $e');
      return false;
    }
  }

  /// Enable internet sharing
  Future<bool> enableInternetSharing() async {
    return await _meshService.enableInternetSharing();
  }

  /// Enable WiFi extender mode
  Future<bool> enableExtenderMode() async {
    return await _meshService.enableExtenderMode();
  }

  /// Leave current network
  Future<void> leaveNetwork() async {
    await _meshService.leaveNetwork();
    notifyListeners();
  }

  @override
  void dispose() {
    _meshService.dispose();
    _channelService.dispose();
    _audioService.dispose();
    super.dispose();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final appProvider = AppProvider();
  
  try {
    await appProvider.initialize();
  } catch (e) {
    debugPrint('Failed to initialize app: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appProvider),
        ChangeNotifierProvider.value(value: MeshNetworkService()),
        ChangeNotifierProvider.value(value: ChannelService()),
        ChangeNotifierProvider.value(value: AudioService()),
      ],
      child: const MeshNetworkApp(),
    ),
  );
}

class MeshNetworkApp extends StatelessWidget {
  const MeshNetworkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mesh Network',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
