# Mesh Network App - Flutter Private Mesh Network

A comprehensive Flutter application for creating private mesh networks with messaging, audio casting, and internet sharing capabilities.

## Features

### 🌐 Private Mesh Network
- **Wi-Fi Direct & Bluetooth** based peer-to-peer connectivity
- Create or join mesh networks without infrastructure
- Works in areas with mobile jammers (no cellular dependency)
- Multi-hop routing support

### 💬 Channel-based Messaging (Slack-like)
- Create public/private channels
- Real-time message broadcasting across the mesh
- Message history with local storage
- Support for text, audio, and system messages

### 🎵 Audio Casting
- **Walkie-Talkie**: Push-to-talk voice communication
- **Music Broadcast**: Share audio with network participants
- Low-latency UDP streaming
- Note: Due to DRM restrictions, direct capture from YouTube/Amazon Music is not possible. Use local files or microphone input instead.

### 📡 Internet Sharing
- **Gateway Mode**: Share mobile data with the entire mesh
- **Extender Mode**: Act as a WiFi repeater to extend range
- Automatic role assignment (Node, Gateway, Extender, Coordinator)

## Architecture

```
lib/
├── main.dart                 # App entry point & providers
├── models/
│   ├── peer.dart            # Device peer model
│   ├── message.dart         # Chat message & channel models
│   └── audio_stream.dart    # Audio streaming models
├── services/
│   ├── mesh_network_service.dart  # Wi-Fi Direct mesh management
│   ├── audio_service.dart         # Audio recording/streaming
│   └── channel_service.dart       # Channel & message management
└── screens/
    ├── home_screen.dart     # Main navigation
    ├── channel_screen.dart  # Chat interface
    ├── audio_screen.dart    # Walkie-talkie & music controls
    └── network_screen.dart  # Network status & configuration
```

## Setup Instructions

### Prerequisites
- Flutter SDK 3.0+
- Android Studio / Android SDK
- Android device with Wi-Fi Direct support (API 29+)
- Minimum 2 devices for testing mesh functionality

### Installation

1. **Clone and navigate to project:**
```bash
cd mesh_network_app
```

2. **Install dependencies:**
```bash
flutter pub get
```

3. **Configure Android permissions:**
   
   The `AndroidManifest.xml` already includes all necessary permissions:
   - Wi-Fi Direct
   - Bluetooth
   - Location (for Wi-Fi scanning)
   - Audio recording
   - Internet sharing

4. **Build and run:**
```bash
flutter run
```

## Important Native Implementation Notes

### ⚠️ Wi-Fi Direct Limitation

The current implementation uses the `wifi_iot` package which has limited Wi-Fi Direct support. For full mesh networking capabilities, you **must** implement native Android code using `WifiP2PManager`:

#### Create MethodChannel for Wi-Fi Direct:

```kotlin
// android/app/src/main/kotlin/com/meshnetwork/mesh_network_app/WifiDirectPlugin.kt
class WifiDirectPlugin : MethodCallHandler {
    private var wifiP2pManager: WifiP2pManager? = null
    private var channel: Channel? = null
    
    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "discoverPeers" -> discoverPeers(result)
            "connect" -> connect(call.argument("address"), result)
            "createGroup" -> createGroup(result)
            // ... implement other methods
        }
    }
}
```

#### Required Native Features:
1. **Peer Discovery**: Use `WifiP2pManager.discoverPeers()`
2. **Connection Management**: Handle `WifiP2pManager.connect()`
3. **Group Owner Negotiation**: Let devices negotiate who becomes hotspot
4. **Socket Communication**: TCP/UDP over Wi-Fi Direct connection
5. **Service Discovery**: Register/find services on the network

### 🔊 Audio Streaming Implementation

For production audio streaming:

1. **Use AudioRecord** for low-latency microphone capture
2. **Implement UDP multicast** for efficient broadcasting
3. **Add Opus codec** for better compression
4. **Handle network jitter** with buffering

### 📱 Internet Sharing

Android requires system-level permissions for true tethering:

```kotlin
// Requires SIGNATURE or PRIVILEGED permission
val connectivityManager = getSystemService(CONNECTIVITY_SERVICE) as ConnectivityManager
connectivityManager.startTethering(TETHERING_WIFI, true, callback, null)
```

For non-rooted devices, guide users to manually enable hotspot.

## Usage Guide

### Creating a Network

1. Open the app on the first device
2. Go to **Network** tab
3. Enter a network name and password
4. Tap **Create**
5. Enable **Internet Gateway** if you want to share mobile data

### Joining a Network

1. Open the app on additional devices
2. Go to **Network** tab
3. Enter the same network name and password
4. Tap **Join**

### Using Channels

1. Navigate to **Channels** tab
2. Messages appear in real-time
3. Create new channels for different topics

### Walkie-Talkie

1. Go to **Audio** tab
2. Hold the microphone button to transmit
3. Release to listen

## Limitations & Considerations

### DRM Restrictions
- Cannot directly capture audio from YouTube, Amazon Music, Spotify, etc.
- These apps use protected audio paths
- Workaround: Share track information, let others play locally

### Range
- Wi-Fi Direct: ~100-200 meters line of sight
- Bluetooth: ~10-30 meters
- Multi-hop can extend effective range

### Battery Usage
- Continuous Wi-Fi/Bluetooth scanning drains battery
- Consider implementing power-saving modes
- Use foreground service for persistent connections

### Security
- Implement WPA2/WPA3 for network encryption
- Add end-to-end encryption for messages
- Verify peer identities

## Testing

### On Real Devices (Required)
Mesh networking cannot be tested on emulators. You need:
- Minimum 2 Android devices with Wi-Fi Direct
- Physical proximity for initial testing

### Debug Mode
Enable verbose logging:
```dart
debugPrint('Mesh: $message');
```

## Future Enhancements

- [ ] Full Wi-Fi Direct native implementation
- [ ] End-to-end encryption for messages
- [ ] File sharing capability
- [ ] Location sharing on mesh
- [ ] Multi-hop routing protocol
- [ ] Offline maps synchronization
- [ ] Emergency beacon feature
- [ ] Integration with external radios (LoRa, etc.)

## Dependencies

- `provider`: State management
- `wifi_iot`: Wi-Fi control (limited)
- `network_info_plus`: Network information
- `flutter_bluetooth_serial`: Bluetooth communication
- `just_audio`: Audio playback
- `record`: Audio recording
- `shared_preferences`: Local storage
- `uuid`: Unique ID generation

## License

MIT License - Feel free to use and modify for your projects.

## Contributing

This is a foundational implementation. Contributions welcome for:
- Native Wi-Fi Direct implementation
- Better audio codecs
- Mesh routing protocols
- Security enhancements
