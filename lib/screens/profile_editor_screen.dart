import 'package:flutter/material.dart';
import '../models/kindle_profile.dart';
import '../services/storage_service.dart';
import '../services/network_scanner.dart';
import '../utils/hex_converter.dart';

class ProfileEditorScreen extends StatefulWidget {
  final StorageService storage;
  final KindleProfile? profile;

  const ProfileEditorScreen({super.key, required this.storage, this.profile});

  @override
  State<ProfileEditorScreen> createState() => _ProfileEditorScreenState();
}

class _ProfileEditorScreenState extends State<ProfileEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameCtrl;
  late TextEditingController _ipCtrl;
  late TextEditingController _portCtrl;
  late TextEditingController _nextHexCtrl;
  late TextEditingController _prevHexCtrl;
  late String _eventTarget;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    final p = widget.profile ?? KindleProfile();
    _nameCtrl = TextEditingController(text: p.name);
    _ipCtrl = TextEditingController(text: p.ipAddress);
    _portCtrl = TextEditingController(text: p.sshPort.toString());
    _nextHexCtrl = TextEditingController(text: p.nextPageHexdump);
    _prevHexCtrl = TextEditingController(text: p.prevPageHexdump);
    _eventTarget = p.eventTarget;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ipCtrl.dispose();
    _portCtrl.dispose();
    _nextHexCtrl.dispose();
    _prevHexCtrl.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final p = (widget.profile ?? KindleProfile()).copyWith(
        name: _nameCtrl.text,
        ipAddress: _ipCtrl.text,
        sshPort: int.tryParse(_portCtrl.text) ?? 2222,
        nextPageHexdump: _nextHexCtrl.text.isNotEmpty ? HexConverter.convertToPrintfCommand(_nextHexCtrl.text, _eventTarget) : '',
        prevPageHexdump: _prevHexCtrl.text.isNotEmpty ? HexConverter.convertToPrintfCommand(_prevHexCtrl.text, _eventTarget) : '',
        eventTarget: _eventTarget,
      );
      
      // If the hexdump input is already a printf command, just use it directly
      if (_nextHexCtrl.text.startsWith('printf')) p.nextPageHexdump = _nextHexCtrl.text;
      if (_prevHexCtrl.text.startsWith('printf')) p.prevPageHexdump = _prevHexCtrl.text;

      await widget.storage.addOrUpdateProfile(p);
      
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _scanNetwork() async {
    setState(() => _isScanning = true);
    
    final devices = await NetworkScanner.scanLAN();
    
    if (!mounted) return;
    setState(() => _isScanning = false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chọn Thiết Bị'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: devices.isEmpty
              ? const Center(child: Text('Không tìm thấy thiết bị nào trong LAN'))
              : ListView.builder(
                  itemCount: devices.length,
                  itemBuilder: (ctx, i) => ListTile(
                    title: Text(devices[i].ip),
                    subtitle: Text(devices[i].mac),
                    onTap: () {
                      _ipCtrl.text = devices[i].ip;
                      Navigator.pop(context);
                    },
                  ),
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.profile == null ? 'Thêm Profile' : 'Sửa Profile'),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _saveProfile),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Tên Profile (VD: Kindle Paperwhite 5)', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'Vui lòng nhập tên' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _ipCtrl,
                    decoration: const InputDecoration(labelText: 'IP Address', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'Vui lòng nhập IP' : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    controller: _portCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'SSH Port', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _isScanning ? null : _scanNetwork,
              icon: _isScanning ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.search),
              label: Text(_isScanning ? 'Đang quét LAN...' : 'Quét LAN tìm Kindle'),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              initialValue: _eventTarget,
              decoration: const InputDecoration(labelText: 'Event Target', border: OutlineInputBorder()),
              items: ['event0', 'event1', 'event2', 'event3'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _eventTarget = v!),
            ),
            const SizedBox(height: 16),
            const Text('Next Page Hexdump (Dán trực tiếp hexdump hoặc lệnh printf):', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nextHexCtrl,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Dán hexdump vào đây...', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            const Text('Previous Page Hexdump:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _prevHexCtrl,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Dán hexdump vào đây...', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
