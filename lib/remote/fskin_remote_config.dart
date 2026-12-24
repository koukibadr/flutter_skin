import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_skin/constants/fskin_constants.dart';
import 'package:flutter_skin/models/project_config.dart';
import 'package:flutter_skin/services/cache_service.dart';
import 'package:flutter_skin/services/skin_service.dart';

/// Singleton class responsible for managing the remote configuration of the skin.
/// It fetches the configuration from the remote server using the provided API key and caches it for
/// subsequent access.
class FskinRemoteConfig {
  static FskinRemoteConfig? _instance;
  static final StreamController<ThemeData> _skinController =
      StreamController<ThemeData>.broadcast();

  late String apiKey;
  String? deviceId;
  ProjectConfig? _cachedConfig;

  SkinService? skinService;
  CacheService? cacheService;

  Stream<ThemeData> get onSkinChanged => _skinController.stream;

  ProjectConfig? get projectConfig {
    if (_instance == null) {
      throw Exception(
        'FskinRemoteConfig must be initialized with FskinRemoteConfig.init()',
      );
    }
    return _instance!._cachedConfig;
  }

  // Private constructor
  FskinRemoteConfig._();

  static FskinRemoteConfig get singleton {
    if (_instance == null) {
      throw Exception(
        'FskinRemoteConfig must be initialized with FskinRemoteConfig.init()',
      );
    }
    return _instance!;
  }

  // Factory method to initialize and get the singleton instance
  static Future<FskinRemoteConfig> init({
    required String apiKey,
    @visibleForTesting SkinService? skinService,
    @visibleForTesting CacheService? cacheService,
  }) async {
    _instance ??= FskinRemoteConfig._();

    if (apiKey.trim().isEmpty ||
        !RegExp(FskinConstants.keyRegex).hasMatch(apiKey)) {
      throw ArgumentError.value(
        apiKey,
        'apiKey',
        'apiKey must be a valid non-empty string',
      );
    }

    _instance!.apiKey = apiKey;
    if (skinService != null) {
      _instance!.skinService = skinService;
    } else {
      _instance!.skinService = SkinService();
    }

    if (cacheService != null) {
      _instance!.cacheService = cacheService;
    } else {
      _instance!.cacheService = CacheService();
    }

    await _instance!.cacheService!.saveApiKey(apiKey);
    await _instance!.registerDevice();
    await _instance!.fetchConfig();
    return _instance!;
  }

  Future<void> clearCacheAndFetchConfig() async {
    await cacheService?.clearCache();
    await fetchConfig();
  }

  Future<void> registerDevice() async {
    deviceId = await skinService?.registerDevice();
  }

  Future<void> fetchConfig() async {
    // Call the skin service to fetch skin for developer and project
    //final skin = await SkinService().getSkin(apiKey);
    _cachedConfig = await skinService?.fetchData(deviceId: deviceId);
    _skinController.add(ThemeData(colorScheme: _cachedConfig?.skin?.colors));
  }

  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }
}
