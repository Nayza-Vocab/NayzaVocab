import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint;

/// Safe wrapper around [FirebaseAnalytics] that never throws when Firebase
/// is uninitialized (e.g. in unit tests or offline/unsupported environments).
class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  FirebaseAnalytics? get _analytics {
    if (Firebase.apps.isEmpty) return null;
    return FirebaseAnalytics.instance;
  }

  FirebaseAnalyticsObserver? get observer {
    final analytics = _analytics;
    if (analytics == null) return null;
    return FirebaseAnalyticsObserver(analytics: analytics);
  }

  Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    try {
      final analytics = _analytics;
      if (analytics == null) return;
      await analytics.logEvent(name: name, parameters: parameters);
    } catch (e) {
      debugPrint('📊 [AnalyticsService] logEvent($name) error: $e');
    }
  }

  Future<void> logQuizStarted({
    required String mode,
    required int wordCount,
  }) =>
      logEvent(
        'quiz_started',
        parameters: {'mode': mode, 'word_count': wordCount},
      );

  Future<void> logQuizCompleted({
    required String mode,
    required int total,
    required int correct,
  }) =>
      logEvent(
        'quiz_completed',
        parameters: {
          'mode': mode,
          'total': total,
          'correct': correct,
          'accuracy': total > 0 ? ((correct * 100) ~/ total) : 0,
        },
      );

  Future<void> logSetCreated({required int wordCount}) =>
      logEvent('set_created', parameters: {'word_count': wordCount});

  Future<void> logLibrarySetDownloaded({required String title}) =>
      logEvent('library_set_downloaded', parameters: {'title': title});

  Future<void> logLanguageChanged(String languageCode) =>
      logEvent('language_changed', parameters: {'language': languageCode});
}
