/// Peer model representing a device in the mesh network
class Peer {
  final String id;
  final String name;
  final String? ipAddress;
  final String? macAddress;
  final PeerType type;
  final DateTime lastSeen;
  final bool isGateway;
  final int signalStrength;

  Peer({
    required this.id,
    required this.name,
    this.ipAddress,
    this.macAddress,
    this.type = PeerType.direct,
    required this.lastSeen,
    this.isGateway = false,
    this.signalStrength = 0,
  });

  Peer copyWith({
    String? id,
    String? name,
    String? ipAddress,
    String? macAddress,
    PeerType? type,
    DateTime? lastSeen,
    bool? isGateway,
    int? signalStrength,
  }) {
    return Peer(
      id: id ?? this.id,
      name: name ?? this.name,
      ipAddress: ipAddress ?? this.ipAddress,
      macAddress: macAddress ?? this.macAddress,
      type: type ?? this.type,
      lastSeen: lastSeen ?? this.lastSeen,
      isGateway: isGateway ?? this.isGateway,
      signalStrength: signalStrength ?? this.signalStrength,
    );
  }
}

enum PeerType {
  direct,      // Direct Wi-Fi Direct connection
  bluetooth,   // Bluetooth connection
  multiHop,    // Connected through other peers
}
