import 'dart:convert';
import 'dart:math';

import 'package:flutter_skin/models/project_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static final CacheService _instance = CacheService._();

  CacheService._();

  factory CacheService() {
    return _instance;
  }

  final sharedPreferences = SharedPreferences.getInstance();

  Future<void> saveApiKey(String apiKey) async {
    final prefs = await sharedPreferences;
    await prefs.setString('apiKey', apiKey);
  }

  Future<String?> getApiKey() async {
    final prefs = await sharedPreferences;
    return prefs.getString('apiKey');
  }

  Future<void> saveProjectConfig(Map<String, dynamic> projectConfig) async {
    final prefs = await sharedPreferences;
    await prefs.setString('projectConfig', jsonEncode(projectConfig));
    await prefs.setString('lastUpdated', DateTime.now().toIso8601String());
  }

  Future<ProjectConfig?> getProjectConfig() async {
    final prefs = await sharedPreferences;
    final projectConfigString = prefs.getString('projectConfig');

    if (projectConfigString != null) {
      final Map<String, dynamic> projectConfig =
          jsonDecode(projectConfigString) as Map<String, dynamic>;
      return ProjectConfig.fromMap(projectConfig);
    }
    return null;
  }

  Future<DateTime?> getLastUpdated() async {
    final prefs = await sharedPreferences;
    final value = prefs.getString('lastUpdated');
    return value != null ? DateTime.parse(value) : null;
  }

  Future<void> clearCache() async {
    final prefs = await sharedPreferences;
    await prefs.remove('projectConfig');
    await prefs.remove('lastUpdated');
  }

  Future<String?> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('fskin_device_id');
  }

  Future<String?> genDeviceId() async {
    final rnd = Random.secure();
    final bytes = List<int>.generate(16, (_) => rnd.nextInt(256));
    final id = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return id;
  }

  Future<bool> saveDeviceId(String deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setString('fskin_device_id', deviceId);
  }
}
