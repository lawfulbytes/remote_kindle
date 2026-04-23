import 'package:dartssh2/dartssh2.dart';
import 'package:flutter/foundation.dart';

class SshService {
  SSHClient? _client;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  Future<bool> connect(String host, int port) async {
    disconnect();
    
    try {
      final socket = await SSHSocket.connect(host, port, timeout: const Duration(seconds: 5));
      _client = SSHClient(
        socket,
        username: 'root',
        onPasswordRequest: () => '', // User specified: root without password
      );
      
      // Wait for auth to complete
      await _client!.authenticated;
      _isConnected = true;
      return true;
    } catch (e) {
      debugPrint('SSH Connect Error: $e');
      _isConnected = false;
      return false;
    }
  }

  void disconnect() {
    _client?.close();
    _client = null;
    _isConnected = false;
  }

  Future<bool> runCommand(String command) async {
    if (!_isConnected || _client == null || _client!.isClosed) {
      return false;
    }
    
    try {
      await _client!.execute(command);
      return true;
    } catch (e) {
      debugPrint('SSH Execute Error: $e');
      return false;
    }
  }
}
