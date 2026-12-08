import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode, kIsWeb;
import 'package:nayza_vocab/core/services/analytics_service.dart';
import 'package:nayza_vocab/core/services/notification_service.dart';
import 'package:nayza_vocab/firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    debugPrint('📩 [FCM] Background message: ${message.messageId}');
  } catch (e) {
    debugPrint('📩 [FCM] Background handler error: $e');
  }
}

/// Manages Firebase Cloud Messaging (FCM): background handler, foreground
/// local-notification display, and topic subscriptions (`all_users`, `lang_*`).
class FcmService {
  static final FcmService _instance = FcmService._internal();
  factory FcmService() => _instance;
  FcmService._internal();

  bool _initialized = false;

  FirebaseMessaging? get _messaging {
    if (kIsWeb || Firebase.apps.isEmpty) return null;
    return FirebaseMessaging.instance;
  }

  Future<void> init({required String languageCode}) async {
    if (_initialized || kIsWeb || Firebase.apps.isEmpty) return;

    try {
      final messaging = _messaging;
      if (messaging == null) return;

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final notif = message.notification;
        if (notif == null) return;
        final title = notif.title ?? 'Nayza Vocab';
        final body = notif.body ?? '';
        NotificationService().showInstantNotification(title, body);
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        AnalyticsService().logEvent(
          'fcm_notification_opened',
          parameters: {'message_id': message.messageId ?? 'unknown'},
        );
      });

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        AnalyticsService().logEvent(
          'fcm_notification_opened',
          parameters: {'message_id': initialMessage.messageId ?? 'unknown'},
        );
      }

      unawaited(_subscribeInitialTopics(messaging, languageCode));
      if (kDebugMode) {
        unawaited(
          messaging.getToken().then((token) {
            debugPrint('🔑 [FCM Token]: $token');
          }).catchError((Object e) {
            debugPrint('🔑 [FCM Token] error: $e');
          }),
        );
      }
      _initialized = true;
      debugPrint('📩 [FcmService] Ready (lang_$languageCode)');
    } catch (e) {
      debugPrint('📩 [FcmService] init error: $e');
    }
  }

  Future<void> _subscribeInitialTopics(
    FirebaseMessaging messaging,
    String languageCode,
  ) async {
    try {
      await messaging.subscribeToTopic('all_users');
      await messaging.subscribeToTopic('lang_$languageCode');
    } catch (e) {
      debugPrint('📩 [FcmService] topic subscribe error: $e');
    }
  }

  Future<void> updateLanguageTopic(
    String newCode, {
    String? oldCode,
  }) async {
    final messaging = _messaging;
    if (messaging == null) return;

    try {
      if (oldCode != null && oldCode != newCode) {
        await messaging.unsubscribeFromTopic('lang_$oldCode');
      }
      await messaging.subscribeToTopic('lang_$newCode');
    } catch (e) {
      debugPrint('📩 [FcmService] updateLanguageTopic error: $e');
    }
  }
}
