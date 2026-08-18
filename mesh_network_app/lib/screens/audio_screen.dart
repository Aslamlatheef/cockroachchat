import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_service.dart';
import '../services/mesh_network_service.dart';
import '../models/audio_stream.dart';

/// Audio control screen for walkie-talkie and music casting
class AudioControlScreen extends StatefulWidget {
  const AudioControlScreen({super.key});

  @override
  State<AudioControlScreen> createState() => _AudioControlScreenState();
}

class _AudioControlScreenState extends State<AudioControlScreen> {
  bool _isPTTPressed = false;

  @override
  Widget build(BuildContext context) {
    return Consumer2<AudioService, MeshNetworkService>(
      builder: (context, audioService, meshService, child) {
        final isConnected = meshService.isConnected;
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Walkie Talkie Section
              _buildSectionTitle('Walkie Talkie'),
              const SizedBox(height: 16),
              _buildWalkieTalkieCard(audioService, isConnected),
              
              const SizedBox(height: 32),
              
              // Music Broadcast Section
              _buildSectionTitle('Music Broadcast'),
              const SizedBox(height: 16),
              _buildMusicBroadcastCard(audioService, isConnected),
              
              const SizedBox(height: 32),
              
              // Active Streams Section
              _buildSectionTitle('Active Streams'),
              const SizedBox(height: 16),
              _buildActiveStreamsList(audioService),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildWalkieTalkieCard(AudioService audioService, bool isConnected) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              audioService.isRecording
                  ? Icons.mic
                  : Icons.mic_none,
              size: 64,
              color: audioService.isRecording
                  ? Colors.red
                  : Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              audioService.isRecording
                  ? 'Transmitting...'
                  : 'Press to Talk',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              isConnected
                  ? 'Hold button to transmit voice'
                  : 'Connect to network first',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTapDown: (_) async {
                if (!isConnected) return;
                setState(() => _isPTTPressed = true);
                await audioService.startWalkieTalkie();
              },
              onTapUp: (_) async {
                setState(() => _isPTTPressed = false);
                await audioService.stopWalkieTalkie();
              },
              onTapCancel: () async {
                setState(() => _isPTTPressed = false);
                await audioService.stopWalkieTalkie();
              },
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isPTTPressed
                      ? Colors.red
                      : isConnected
                          ? Colors.teal
                          : Colors.grey,
                  boxShadow: _isPTTPressed
                      ? [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ]
                      : null,
                ),
                child: const Icon(
                  Icons.mic,
                  size: 48,
                  color: Colors.white,
                ),
              ),
            ),
            if (_isPTTPressed) ...[
              const SizedBox(height: 16),
              const Text(
                'RELEASE TO SEND',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMusicBroadcastCard(AudioService audioService, bool isConnected) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  audioService.isBroadcasting
                      ? Icons.music_note
                      : Icons.music_note_off,
                  size: 48,
                  color: audioService.isBroadcasting
                      ? Colors.teal
                      : Colors.grey,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        audioService.isBroadcasting
                            ? 'Broadcasting Music'
                            : 'Start Music Broadcast',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isConnected
                            ? 'Share your music with the network'
                            : 'Connect to network first',
                        style: TextStyle(
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (audioService.isBroadcasting) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Now Playing'),
                  TextButton.icon(
                    icon: const Icon(Icons.stop),
                    label: const Text('Stop'),
                    onPressed: () => audioService.stopMusicBroadcast(),
                  ),
                ],
              ),
            ] else ...[
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Track Name (Optional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.music_note),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Artist (Optional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Broadcasting'),
                onPressed: isConnected
                    ? () async {
                        // In production, integrate with music player apps
                        // via Android's MediaSession API
                        await audioService.startMusicBroadcast(
                          channelId: 'general',
                          trackName: 'Unknown Track',
                          artist: 'Unknown Artist',
                        );
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Note: Due to DRM restrictions, direct capture from '
                              'YouTube/Amazon Music is not possible. Use local files '
                              'or microphone input instead.',
                            ),
                            duration: Duration(seconds: 5),
                          ),
                        );
                      }
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActiveStreamsList(AudioService audioService) {
    final activeStream = audioService.activeStream;
    
    if (activeStream == null || !activeStream.isActive) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No active streams',
            style: TextStyle(color: Colors.grey[400]),
          ),
        ),
      );
    }

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal,
          child: const Icon(Icons.music_note, color: Colors.white),
        ),
        title: Text(activeStream.trackName ?? 'Unknown Track'),
        subtitle: Text(
          '${activeStream.broadcasterName} • ${activeStream.listeners} listening',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.volume_up),
          onPressed: () {
            // Join the audio stream
          },
        ),
      ),
    );
  }
}
