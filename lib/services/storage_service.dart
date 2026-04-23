import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/kindle_profile.dart';

class StorageService {
  static const String _profilesKey = 'kindle_profiles';
  static const String _activeProfileIdKey = 'active_profile_id';
  static const String _gestureModeKey = 'gesture_mode'; // 0: swipe up/down, 1: swipe left/right
  static const String _reverseButtonsKey = 'reverse_buttons';
  static const String _backgroundListenKey = 'background_listen';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // Profiles
  List<KindleProfile> getProfiles() {
    final String? profilesJson = _prefs.getString(_profilesKey);
    if (profilesJson == null) return [];

    final List<dynamic> decodedList = jsonDecode(profilesJson);
    return decodedList.map((item) => KindleProfile.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> saveProfiles(List<KindleProfile> profiles) async {
    final String encodedList = jsonEncode(profiles.map((p) => p.toJson()).toList());
    await _prefs.setString(_profilesKey, encodedList);
  }

  Future<void> addOrUpdateProfile(KindleProfile profile) async {
    final profiles = getProfiles();
    final index = profiles.indexWhere((p) => p.id == profile.id);
    if (index >= 0) {
      profiles[index] = profile;
    } else {
      profiles.add(profile);
    }
    await saveProfiles(profiles);
  }

  Future<void> deleteProfile(String id) async {
    final profiles = getProfiles();
    profiles.removeWhere((p) => p.id == id);
    await saveProfiles(profiles);
  }

  String? getActiveProfileId() {
    return _prefs.getString(_activeProfileIdKey);
  }

  Future<void> setActiveProfileId(String? id) async {
    if (id == null) {
      await _prefs.remove(_activeProfileIdKey);
    } else {
      await _prefs.setString(_activeProfileIdKey, id);
    }
  }

  KindleProfile? getActiveProfile() {
    final profiles = getProfiles();
    if (profiles.isEmpty) return null;
    final activeId = getActiveProfileId();
    if (activeId == null) return profiles.first;
    
    try {
      return profiles.firstWhere((p) => p.id == activeId);
    } catch (_) {
      return profiles.first;
    }
  }

  // Settings
  int getGestureMode() => _prefs.getInt(_gestureModeKey) ?? 0;
  Future<void> setGestureMode(int mode) => _prefs.setInt(_gestureModeKey, mode);

  bool getReverseButtons() => _prefs.getBool(_reverseButtonsKey) ?? false;
  Future<void> setReverseButtons(bool value) => _prefs.setBool(_reverseButtonsKey, value);

  bool getBackgroundListen() => _prefs.getBool(_backgroundListenKey) ?? true;
  Future<void> setBackgroundListen(bool value) => _prefs.setBool(_backgroundListenKey, value);
}
