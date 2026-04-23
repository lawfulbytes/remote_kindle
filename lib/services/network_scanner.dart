import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:network_info_plus/network_info_plus.dart';

class NetworkDevice {
  final String ip;
  final String mac;

  NetworkDevice({required this.ip, required this.mac});
}

class NetworkScanner {
  static Future<List<NetworkDevice>> scanLAN() async {
    final info = NetworkInfo();
    final wifiIP = await info.getWifiIP();
    
    if (wifiIP == null) return [];

    final subnet = wifiIP.substring(0, wifiIP.lastIndexOf('.'));
    final List<Future<void>> pingTasks = [];

    // Ping sweep to populate ARP table
    for (int i = 1; i < 255; i++) {
      final ip = '$subnet.$i';
      pingTasks.add(_pingIp(ip));
    }
    
    // Wait for all pings with a timeout
    await Future.wait(pingTasks).timeout(const Duration(seconds: 3), onTimeout: () => []);

    return await _readArpTable(subnet);
  }

  static Future<void> _pingIp(String ip) async {
    try {
      final socket = await Socket.connect(ip, 22, timeout: const Duration(milliseconds: 500));
      socket.destroy();
    } catch (_) {
      // Ignored, just trying to populate ARP table
    }
  }

  static Future<List<NetworkDevice>> _readArpTable(String subnet) async {
    final devices = <NetworkDevice>[];
    try {
      final result = await Process.run('arp', ['-a']);
      final lines = result.stdout.toString().split('\n');
      
      final ipRegex = RegExp(r'\b(?:[0-9]{1,3}\.){3}[0-9]{1,3}\b');
      final macRegex = RegExp(r'\b(?:[0-9a-fA-F]{2}[:-]){5}[0-9a-fA-F]{2}\b');

      for (var line in lines) {
        final ipMatch = ipRegex.firstMatch(line);
        final macMatch = macRegex.firstMatch(line);
        
        if (ipMatch != null && macMatch != null) {
          final ip = ipMatch.group(0)!;
          final mac = macMatch.group(0)!;
          
          if (ip.startsWith(subnet) && !ip.endsWith('.255') && mac != '00:00:00:00:00:00' && mac != 'ff:ff:ff:ff:ff:ff') {
            devices.add(NetworkDevice(ip: ip, mac: mac));
          }
        }
      }
    } catch (e) {
      debugPrint('ARP scan error: $e');
    }
    return devices;
  }
}
