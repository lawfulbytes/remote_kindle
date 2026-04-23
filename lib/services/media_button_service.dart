import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import '../services/ssh_service.dart';
import '../services/storage_service.dart';

@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(MediaButtonTaskHandler());
}

class MediaButtonTaskHandler extends TaskHandler {
  final EventChannel _volumeChannel = const EventChannel('remote_kindle/volume');
  SshService? _sshService;
  StorageService? _storageService;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    _storageService = await StorageService.init();
    _sshService = SshService();
    
    // Connect to Kindle
    final profile = _storageService?.getActiveProfile();
    if (profile != null) {
      await _sshService?.connect(profile.ipAddress, profile.sshPort);
    }

    _volumeChannel.receiveBroadcastStream().listen((event) async {
      if (event == 'volume_up') {
        _handlePageTurn(isNext: true);
      } else if (event == 'volume_down') {
        _handlePageTurn(isNext: false);
      }
    });
  }

  Future<void> _handlePageTurn({required bool isNext}) async {
    final reverse = _storageService?.getReverseButtons() ?? false;
    final actuallyNext = reverse ? !isNext : isNext;
    
    final profile = _storageService?.getActiveProfile();
    if (profile == null) return;
    
    final command = actuallyNext ? profile.nextPageHexdump : profile.prevPageHexdump;
    if (command.isNotEmpty && _sshService != null) {
      if (!_sshService!.isConnected) {
        await _sshService!.connect(profile.ipAddress, profile.sshPort);
      }
      await _sshService!.runCommand(command);
    }
  }

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isDestroyed) async {
    _sshService?.disconnect();
  }
}

class MediaButtonService {
  static Future<void> initForegroundTask() async {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'kindle_remote_foreground',
        channelName: 'Kindle Remote Background Service',
        channelDescription: 'Listening for volume keys to turn pages',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(5000),
        autoRunOnBoot: false,
        allowWakeLock: false,
        allowWifiLock: true,
      ),
    );
  }

  static Future<void> startService() async {
    if (await FlutterForegroundTask.isRunningService) return;

    await FlutterForegroundTask.startService(
      notificationTitle: 'Kindle Remote Active',
      notificationText: 'Listening for volume keys...',
      callback: startCallback,
    );
  }

  static Future<void> stopService() async {
    await FlutterForegroundTask.stopService();
  }
}
