import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart' show debugPrint;

/// Safe wrapper around [FirebaseRemoteConfig] with sensible defaults and
/// non-blocking fetch on startup.
class RemoteConfigService {
  static final RemoteConfigService _instance = RemoteConfigService._internal();
  factory RemoteConfigService() => _instance;
  RemoteConfigService._internal();

  static const Map<String, Object> _defaults = {
    'review_enabled': true,
    'review_min_quizzes': 1,
    'review_min_accuracy': 50,
    'review_cooldown_days': 30,
    'min_supported_version': '1.0.0',
  };

  FirebaseRemoteConfig? get _remoteConfig {
    if (Firebase.apps.isEmpty) return null;
    return FirebaseRemoteConfig.instance;
  }

  Future<void> init() async {
    try {
      final rc = _remoteConfig;
      if (rc == null) return;

      await rc.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(hours: 12),
        ),
      );
      await rc.setDefaults(_defaults);

      // Fetch in background so offline/slow networks never block app launch.
      unawaited(
        rc.fetchAndActivate().catchError((Object e) {
          debugPrint('⚙️ [RemoteConfigService] fetchAndActivate error: $e');
          return false;
        }),
      );
    } catch (e) {
      debugPrint('⚙️ [RemoteConfigService] init error: $e');
    }
  }

  bool get reviewEnabled =>
      _remoteConfig?.getBool('review_enabled') ??
      (_defaults['review_enabled'] as bool);

  int get reviewMinQuizzes =>
      _remoteConfig?.getInt('review_min_quizzes') ??
      (_defaults['review_min_quizzes'] as int);

  int get reviewMinAccuracy =>
      _remoteConfig?.getInt('review_min_accuracy') ??
      (_defaults['review_min_accuracy'] as int);

  int get reviewCooldownDays =>
      _remoteConfig?.getInt('review_cooldown_days') ??
      (_defaults['review_cooldown_days'] as int);

  String get minSupportedVersion =>
      _remoteConfig?.getString('min_supported_version') ??
      (_defaults['min_supported_version'] as String);
}
