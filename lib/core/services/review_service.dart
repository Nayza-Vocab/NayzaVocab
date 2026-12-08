import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:in_app_review/in_app_review.dart';
import 'package:nayza_vocab/core/services/analytics_service.dart';
import 'package:nayza_vocab/core/services/remote_config_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages Google Play In-App Review prompts with version, cooldown,
/// and quiz-performance guards controlled via [RemoteConfigService].
class ReviewService {
  static final ReviewService _instance = ReviewService._internal();
  factory ReviewService() => _instance;
  ReviewService._internal();

  static const _keyCompletedQuizzes = 'review_completed_quizzes';
  static const _keyLastPromptMs = 'review_last_prompt_ms';
  static const _keyLastVersion = 'review_last_version';

  Future<void> recordQuizCompletedAndMaybePrompt({
    required int accuracy,
    required int totalWords,
  }) async {
    if (kIsWeb || totalWords <= 0) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final count = (prefs.getInt(_keyCompletedQuizzes) ?? 0) + 1;
      await prefs.setInt(_keyCompletedQuizzes, count);

      final rc = RemoteConfigService();
      if (!rc.reviewEnabled) return;
      if (count < rc.reviewMinQuizzes) return;
      if (accuracy < rc.reviewMinAccuracy) return;

      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
      final lastVersion = prefs.getString(_keyLastVersion);
      if (lastVersion == currentVersion) return;

      final lastPromptMs = prefs.getInt(_keyLastPromptMs) ?? 0;
      if (lastPromptMs > 0) {
        final daysSince = DateTime.now()
            .difference(DateTime.fromMillisecondsSinceEpoch(lastPromptMs))
            .inDays;
        if (daysSince < rc.reviewCooldownDays) return;
      }

      final inAppReview = InAppReview.instance;
      if (!await inAppReview.isAvailable()) return;

      await inAppReview.requestReview();
      await prefs.setString(_keyLastVersion, currentVersion);
      await prefs.setInt(
        _keyLastPromptMs,
        DateTime.now().millisecondsSinceEpoch,
      );
      await AnalyticsService().logEvent(
        'in_app_review_requested',
        parameters: {'quiz_count': count, 'accuracy': accuracy},
      );
    } catch (e) {
      debugPrint('⭐ [ReviewService] prompt error: $e');
    }
  }
}
