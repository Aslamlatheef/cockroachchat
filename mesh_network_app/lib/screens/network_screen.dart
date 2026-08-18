import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/mesh_network_service.dart';
import '../models/peer.dart';

/// Network status and management screen
class NetworkStatusScreen extends StatefulWidget {
  const NetworkStatusScreen({super.key});

  @override
  State<NetworkStatusScreen> createState() => _NetworkStatusScreenState();
}

class _NetworkStatusScreenState extends State<NetworkStatusScreen> {
  final TextEditingController _networkNameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isCreating = false;

  @override
  void dispose() {
    _networkNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MeshNetworkService>(
      builder: (context, meshService, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Connection Status Card
              _buildStatusCard(meshService),
              
              const SizedBox(height: 24),
              
              // Network Actions
              _buildNetworkActions(meshService),
              
              const SizedBox(height: 24),
              
              // Device Role
              _buildDeviceRoleCard(meshService),
              
              const SizedBox(height: 24),
              
              // Connected Peers
              _buildPeersList(meshService),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusCard(MeshNetworkService meshService) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getStatusIcon(meshService.status),
                  size: 48,
                  color: _getStatusColor(meshService.status),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Network Status',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[400],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getStatusText(meshService.status),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _buildInfoRow('Device ID', meshService.deviceId ?? 'Unknown'),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Role',
              _getRoleText(meshService.role),
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Peers',
              '${meshService.peers.length} connected',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkActions(MeshNetworkService meshService) {
    if (meshService.isConnected) {
      return Card(
        color: Colors.red.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Connected to Network',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Leave Network'),
                onPressed: () async {
                  await meshService.leaveNetwork();
                  setState(() {});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Create or Join Network',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _networkNameController,
              decoration: const InputDecoration(
                labelText: 'Network Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.wifi),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Create'),
                    onPressed: _isCreating
                        ? null
                        : () async {
                            setState(() => _isCreating = true);
                            await meshService.createNetwork(
                              _networkNameController.text,
                            );
                            setState(() => _isCreating = false);
                          },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.login),
                    label: const Text('Join'),
                    onPressed: _isCreating
                        ? null
                        : () async {
                            setState(() => _isCreating = true);
                            await meshService.joinNetwork(
                              _networkNameController.text,
                              _passwordController.text,
                            );
                            setState(() => _isCreating = false);
                          },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceRoleCard(MeshNetworkService meshService) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Device Role',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildRoleOption(
              context,
              meshService,
              'Internet Gateway',
              Icons.router,
              'Share your mobile internet with the network',
              DeviceRole.gateway,
            ),
            const Divider(height: 24),
            _buildRoleOption(
              context,
              meshService,
              'WiFi Extender',
              Icons.signal_cellular_alt,
              'Extend network range by repeating signals',
              DeviceRole.extender,
            ),
            const Divider(height: 24),
            _buildRoleOption(
              context,
              meshService,
              'Regular Node',
              Icons.devices,
              'Participate in the mesh network',
              DeviceRole.node,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleOption(
    BuildContext context,
    MeshNetworkService meshService,
    String title,
    IconData icon,
    String description,
    DeviceRole role,
  ) {
    final isActive = meshService.role == role;
    
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? Colors.teal : Colors.grey,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(description),
      trailing: isActive
          ? const Icon(Icons.check_circle, color: Colors.teal)
          : null,
      onTap: () async {
        switch (role) {
          case DeviceRole.gateway:
            await meshService.enableInternetSharing();
            break;
          case DeviceRole.extender:
            await meshService.enableExtenderMode();
            break;
          default:
            break;
        }
      },
    );
  }

  Widget _buildPeersList(MeshNetworkService meshService) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Connected Peers',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () async {
                    await meshService.scanPeers();
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (meshService.peers.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No peers connected',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: meshService.peers.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final peer = meshService.peers[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: peer.isGateway
                          ? Colors.orange
                          : Colors.teal,
                      child: Icon(
                        peer.isGateway
                            ? Icons.router
                            : Icons.phone_android,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    title: Text(peer.name),
                    subtitle: Text(
                      '${peer.type.toString().split('.').last} • '
                      'Signal: ${peer.signalStrength}dBm',
                    ),
                    trailing: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _getSignalColor(peer.signalStrength),
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey[400]),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  IconData _getStatusIcon(MeshStatus status) {
    switch (status) {
      case MeshStatus.connected:
        return Icons.wifi;
      case MeshStatus.gateway:
        return Icons.router;
      case MeshStatus.extender:
        return Icons.signal_cellular_alt;
      case MeshStatus.searching:
        return Icons.wifi_find;
      case MeshStatus.disconnected:
        return Icons.wifi_off;
      case MeshStatus.isolated:
        return Icons.signal_wifi_off;
    }
  }

  Color _getStatusColor(MeshStatus status) {
    switch (status) {
      case MeshStatus.connected:
      case MeshStatus.gateway:
      case MeshStatus.extender:
        return Colors.green;
      case MeshStatus.searching:
        return Colors.orange;
      case MeshStatus.disconnected:
      case MeshStatus.isolated:
        return Colors.red;
    }
  }

  String _getStatusText(MeshStatus status) {
    switch (status) {
      case MeshStatus.connected:
        return 'Connected';
      case MeshStatus.gateway:
        return 'Internet Gateway';
      case MeshStatus.extender:
        return 'WiFi Extender';
      case MeshStatus.searching:
        return 'Searching...';
      case MeshStatus.disconnected:
        return 'Disconnected';
      case MeshStatus.isolated:
        return 'Isolated';
    }
  }

  String _getRoleText(DeviceRole role) {
    switch (role) {
      case DeviceRole.gateway:
        return 'Gateway';
      case DeviceRole.extender:
        return 'Extender';
      case DeviceRole.coordinator:
        return 'Coordinator';
      case DeviceRole.node:
        return 'Node';
    }
  }

  Color _getSignalColor(int signalStrength) {
    if (signalStrength >= -50) return Colors.green;
    if (signalStrength >= -70) return Colors.orange;
    return Colors.red;
  }
}
