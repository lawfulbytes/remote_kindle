import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/ssh_service.dart';
import '../services/storage_service.dart';
import '../services/media_button_service.dart';
import '../models/kindle_profile.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final StorageService storage;

  const HomeScreen({super.key, required this.storage});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final SshService _sshService = SshService();
  bool _isConnected = false;
  bool _isConnecting = false;
  KindleProfile? _activeProfile;
  final EventChannel _volumeChannel = const EventChannel('remote_kindle/volume');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadProfileAndConnect();
    
    // Listen to volume events in foreground
    _volumeChannel.receiveBroadcastStream().listen((event) {
      if (event == 'volume_up') {
        _handlePageTurn(isNext: true);
      } else if (event == 'volume_down') {
        _handlePageTurn(isNext: false);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sshService.disconnect();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadProfileAndConnect();
    } else if (state == AppLifecycleState.paused) {
      if (widget.storage.getBackgroundListen()) {
        MediaButtonService.startService();
      }
    }
  }

  Future<void> _loadProfileAndConnect() async {
    setState(() {
      _activeProfile = widget.storage.getActiveProfile();
      _isConnecting = true;
    });

    if (_activeProfile != null) {
      final success = await _sshService.connect(_activeProfile!.ipAddress, _activeProfile!.sshPort);
      setState(() {
        _isConnected = success;
        _isConnecting = false;
      });
    } else {
      setState(() {
        _isConnecting = false;
      });
    }
  }

  Future<void> _handlePageTurn({required bool isNext}) async {
    final reverse = widget.storage.getReverseButtons();
    final actuallyNext = reverse ? !isNext : isNext;
    
    if (_activeProfile == null || !_isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa kết nối đến Kindle')),
      );
      return;
    }
    
    final command = actuallyNext ? _activeProfile!.nextPageHexdump : _activeProfile!.prevPageHexdump;
    if (command.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa cài đặt lệnh chuyển trang trong Profile')),
      );
      return;
    }

    await _sshService.runCommand(command);
  }

  void _onPanEnd(DragEndDetails details) {
    final mode = widget.storage.getGestureMode();
    // mode 0: up/down, mode 1: left/right
    
    if (mode == 0) {
      if (details.velocity.pixelsPerSecond.dy < -300) { // Swipe up
        _handlePageTurn(isNext: true);
      } else if (details.velocity.pixelsPerSecond.dy > 300) { // Swipe down
        _handlePageTurn(isNext: false);
      }
    } else {
      if (details.velocity.pixelsPerSecond.dx < -300) { // Swipe left
        _handlePageTurn(isNext: true);
      } else if (details.velocity.pixelsPerSecond.dx > 300) { // Swipe right
        _handlePageTurn(isNext: false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kindle Remote', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SettingsScreen(storage: widget.storage)),
              );
              _loadProfileAndConnect();
            },
          ),
        ],
      ),
      body: GestureDetector(
        onPanEnd: _onPanEnd,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0D1117), Color(0xFF161B22)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatusCard(),
              const SizedBox(height: 60),
              _buildControlButton('Prev Page', Icons.arrow_back_ios, false),
              const SizedBox(height: 30),
              _buildControlButton('Next Page', Icons.arrow_forward_ios, true),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Vuốt hoặc dùng nút âm lượng để chuyển trang', 
                  style: TextStyle(color: Colors.grey, fontSize: 14)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isConnecting ? Colors.orange : (_isConnected ? Colors.green : Colors.red),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _activeProfile?.name ?? 'No profile selected',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  _isConnecting ? 'Connecting...' : (_isConnected ? 'Connected' : 'Disconnected'),
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProfileAndConnect,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton(String text, IconData icon, bool isNext) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _handlePageTurn(isNext: isNext),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 200,
          height: 120,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isNext 
                ? [const Color(0xFF6C63FF), const Color(0xFF8A84FF)]
                : [const Color(0xFF21262D), const Color(0xFF30363D)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: isNext ? const Color(0xFF6C63FF).withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.2),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: Colors.white),
              const SizedBox(height: 10),
              Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
