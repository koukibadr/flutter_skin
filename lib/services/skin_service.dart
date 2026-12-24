import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_skin/constants/fskin_constants.dart';
import 'package:flutter_skin/models/device_registration_response.dart';
import 'package:flutter_skin/models/project_config.dart';
import 'package:flutter_skin/services/cache_service.dart';
import 'package:flutter_skin/services/fskin_logger.dart';
import 'package:http/http.dart' as http;

/// Singleton service class responsible for fetching the skin configuration from the remote server.
/// This class abstracts the network communication and provides a method to retrieve the ProjectConfig
class SkinService {
  static final SkinService _instance = SkinService._();
  final FskinLogger _logger = FskinLogger();
  final CacheService _cacheService = CacheService();

  SkinService._();

  factory SkinService() {
    return _instance;
  }

  String getDeviceOs() {
    if (kIsWeb) return 'web';

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      default:
        return 'desktop';
    }
  }

  Future<String?> registerDevice() async {
    var deviceId = await _cacheService.getDeviceId();

    if (deviceId == null) {
      deviceId = await _cacheService.saveDeviceId();
    } else {
      return deviceId;
    }

    _logger.logMessage('Registering device for the provided apiKey.');
    var client = http.Client();

    try {
      final apiKey = await _cacheService.getApiKey();
      var response = await client
          .post(
            Uri.https(FskinConstants.baseUrl, 'fskin/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'apiKey': apiKey,
              "deviceId": deviceId,
              "deviceOS": getDeviceOs(),
            }),
          )
          .timeout(const Duration(seconds: 5));

      _logger.logMessage(
        'Received response with status code: ${response.statusCode}',
      );

      if (response.statusCode != 200) {
        _logger.logError(
          'Error while registering device: ${response.statusCode}',
          errorObject: response,
        );
      }
      var decodedResponse =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      var device = DeviceRegistrationResponse.fromMap(decodedResponse);

      _logger.logMessage('Device registered successfully.');
      return device.device?.id;
    } catch (e) {
      _logger.logError('Error registering device: $e', errorObject: e);
      return null;
    } finally {
      client.close();
    }
  }

  Future<ProjectConfig?> fetchData({String? deviceId}) async {
    _logger.logMessage('Fetching skin configuration for the provided apiKey.');
    var client = http.Client();
    try {
      final apiKey = await _cacheService.getApiKey();
      var response = await client
          .post(
            Uri.https(FskinConstants.baseUrl, 'fskin/skin'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'apiKey': apiKey, "deviceId": deviceId}),
          )
          .timeout(const Duration(seconds: 5));

      _logger.logMessage(
        'Received response with status code: ${response.statusCode}',
      );

      if (response.statusCode == 404) {
        _logger.logMessage(
          'No skin configuration found for the provided apiKey.',
        );
        return null;
      } else if (response.statusCode != 200) {
        _logger.logError(
          'Error fetching skin configuration: ${response.statusCode}',
          errorObject: response,
        );
        return await getCachedConfig();
      }

      var decodedResponse =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      var projectConfig = ProjectConfig.fromMap(decodedResponse);
      _cacheService.saveProjectConfig(decodedResponse);
      return projectConfig;
    } catch (e) {
      _logger.logError('Error fetching skin configuration: $e', errorObject: e);
      return await getCachedConfig();
    } finally {
      client.close();
    }
  }

  Future<ProjectConfig?> getCachedConfig() async {
    final savedProjectConfig = await _cacheService.getProjectConfig();
    final savedLastUpdated = await _cacheService.getLastUpdated();

    if (savedProjectConfig != null && savedLastUpdated != null) {
      final currentTime = DateTime.now();
      final difference = currentTime.difference(savedLastUpdated);
      // If the cached data is less than or equal to 3 days old, return the cached configuration
      if (difference.inDays <= 3) {
        _logger.logMessage(
          'Using cached skin configuration. Last updated: $savedLastUpdated',
        );
        return savedProjectConfig;
      }
    }
    return null;
  }
}
