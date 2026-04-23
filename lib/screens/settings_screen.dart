import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/kindle_profile.dart';
import 'profile_editor_screen.dart';

class SettingsScreen extends StatefulWidget {
  final StorageService storage;

  const SettingsScreen({super.key, required this.storage});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<KindleProfile> _profiles = [];
  String? _activeProfileId;
  int _gestureMode = 0;
  bool _reverseButtons = false;
  bool _backgroundListen = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    setState(() {
      _profiles = widget.storage.getProfiles();
      _activeProfileId = widget.storage.getActiveProfileId();
      _gestureMode = widget.storage.getGestureMode();
      _reverseButtons = widget.storage.getReverseButtons();
      _backgroundListen = widget.storage.getBackgroundListen();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle('CẤU HÌNH THIẾT BỊ (PROFILES)'),
          ..._profiles.map((p) => _buildProfileCard(p)),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfileEditorScreen(storage: widget.storage)),
              );
              _loadSettings();
            },
            icon: const Icon(Icons.add),
            label: const Text('Thêm Profile Mới'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 30),
          
          _buildSectionTitle('TUỲ CHỈNH ĐIỀU KHIỂN'),
          _buildSettingTile(
            title: 'Thao tác vuốt',
            subtitle: _gestureMode == 0 ? 'Vuốt Lên/Xuống' : 'Vuốt Trái/Phải',
            trailing: const Icon(Icons.swap_horiz),
            onTap: () async {
              await widget.storage.setGestureMode(_gestureMode == 0 ? 1 : 0);
              _loadSettings();
            },
          ),
          SwitchListTile(
            title: const Text('Đảo ngược nút bấm'),
            subtitle: const Text('Hoán đổi thao tác Next/Prev'),
            value: _reverseButtons,
            activeThumbColor: Theme.of(context).colorScheme.primary,
            onChanged: (val) async {
              await widget.storage.setReverseButtons(val);
              _loadSettings();
            },
          ),
          SwitchListTile(
            title: const Text('Lắng nghe khi tắt màn hình'),
            subtitle: const Text('Sử dụng nút âm lượng để chuyển trang khi app chạy ngầm'),
            value: _backgroundListen,
            activeThumbColor: Theme.of(context).colorScheme.primary,
            onChanged: (val) async {
              await widget.storage.setBackgroundListen(val);
              _loadSettings();
            },
          ),
          const SizedBox(height: 30),
          
          _buildSectionTitle('THÔNG TIN'),
          const ListTile(
            title: Text('Tác giả'),
            subtitle: Text('Vũ Minh Hiếu'),
            leading: Icon(Icons.person),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.secondary,
          fontWeight: FontWeight.bold,
          fontSize: 14,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildProfileCard(KindleProfile profile) {
    final isActive = profile.id == _activeProfileId;
    return Card(
      color: isActive ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2) : Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive ? Theme.of(context).colorScheme.primary : Colors.transparent,
          width: 2,
        ),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(profile.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${profile.ipAddress}:${profile.sshPort}'),
        leading: Icon(isActive ? Icons.check_circle : Icons.book, 
          color: isActive ? Theme.of(context).colorScheme.primary : Colors.grey),
        onTap: () async {
          await widget.storage.setActiveProfileId(profile.id);
          _loadSettings();
        },
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.grey),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfileEditorScreen(storage: widget.storage, profile: profile)),
                );
                _loadSettings();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () async {
                await widget.storage.deleteProfile(profile.id);
                if (isActive) await widget.storage.setActiveProfileId(null);
                _loadSettings();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile({required String title, required String subtitle, required Widget trailing, required VoidCallback onTap}) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
