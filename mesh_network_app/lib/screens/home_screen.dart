import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/mesh_network_service.dart';
import '../models/audio_stream.dart';
import 'channel_screen.dart';
import 'audio_screen.dart';
import 'network_screen.dart';

/// Home screen with navigation to all major features
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ChannelListScreen(),
    const AudioControlScreen(),
    const NetworkStatusScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesh Network'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Consumer<MeshNetworkService>(
            builder: (context, service, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Row(
                  children: [
                    _buildStatusIndicator(service.status),
                    const SizedBox(width: 8),
                    Text(
                      _getStatusText(service.status),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Channels',
          ),
          NavigationDestination(
            icon: Icon(Icons.music_note_outlined),
            selectedIcon: Icon(Icons.music_note),
            label: 'Audio',
          ),
          NavigationDestination(
            icon: Icon(Icons.wifi_outlined),
            selectedIcon: Icon(Icons.wifi),
            label: 'Network',
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(MeshStatus status) {
    Color color;
    switch (status) {
      case MeshStatus.connected:
      case MeshStatus.gateway:
      case MeshStatus.extender:
        color = Colors.green;
        break;
      case MeshStatus.searching:
        color = Colors.orange;
        break;
      case MeshStatus.disconnected:
      case MeshStatus.isolated:
        color = Colors.red;
        break;
    }

    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  String _getStatusText(MeshStatus status) {
    switch (status) {
      case MeshStatus.connected:
        return 'Connected';
      case MeshStatus.gateway:
        return 'Gateway';
      case MeshStatus.extender:
        return 'Extender';
      case MeshStatus.searching:
        return 'Searching...';
      case MeshStatus.disconnected:
        return 'Disconnected';
      case MeshStatus.isolated:
        return 'Isolated';
    }
  }
}
