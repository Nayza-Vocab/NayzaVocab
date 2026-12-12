import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nayza_vocab/core/services/analytics_service.dart';
import 'package:nayza_vocab/core/services/fcm_service.dart';
import 'package:nayza_vocab/core/services/notification_service.dart';
import 'package:nayza_vocab/core/utils/audio_helper.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_setup.dart';

class SettingsProvider with ChangeNotifier {
  final SharedPreferences _prefs;
  
  bool _isMuted = false;
  String _languageCode = 'uz';
  bool _hasSeenOnboarding = false;
  double _speechRate = 0.5;

  // User Profile Data
  String? _userName;
  int? _userAge;
  String _targetLanguage = 'English';

  SettingsProvider(this._prefs) {
    _loadSettings();
  }

  // Getters
  bool get isMuted => _isMuted;
  String get languageCode => _languageCode;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  double get speechRate => _speechRate;
  String? get userName => _userName;
  int? get userAge => _userAge;
  String get targetLanguage => _targetLanguage;

  void _loadSettings() {
    _isMuted = _prefs.getBool('is_muted') ?? false;
    AudioHelper().restoreMuted(_isMuted);
    _languageCode = _prefs.getString('language_code') ?? _detectSystemLocale();
    _hasSeenOnboarding = _prefs.getBool('has_seen_onboarding') ?? false;
    _speechRate = _prefs.getDouble('tts_speech_rate') ?? 0.5;
    AudioHelper().setSpeechRate(_speechRate);
    _userName = _prefs.getString('user_name');
    _userAge = _prefs.getInt('user_age');
    _targetLanguage = _prefs.getString('target_language') ?? 'English';
    notifyListeners();
  }

  static String _detectSystemLocale() {
    const supported = {'uz', 'en', 'ru', 'ar', 'de', 'ko'};
    final sysCode = PlatformDispatcher.instance.locale.languageCode;
    return supported.contains(sysCode) ? sysCode : 'en';
  }

  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate;
    await _prefs.setDouble('tts_speech_rate', rate);
    AudioHelper().setSpeechRate(rate);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    int? age,
    required String targetLanguage,
  }) async {
    final trimmedName = name.trim();
    _userName = trimmedName.isEmpty ? null : trimmedName;
    _userAge = (age != null && age > 0) ? age : null;
    _targetLanguage = targetLanguage.trim().isEmpty ? 'English' : targetLanguage.trim();

    if (_userName == null) {
      await _prefs.remove('user_name');
    } else {
      await _prefs.setString('user_name', _userName!);
    }
    if (_userAge == null) {
      await _prefs.remove('user_age');
    } else {
      await _prefs.setInt('user_age', _userAge!);
    }
    await _prefs.setString('target_language', _targetLanguage);
    notifyListeners();
  }

  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    AudioHelper().isMuted = _isMuted;
    await _prefs.setBool('is_muted', _isMuted);
    notifyListeners();
  }

  QuizSetup get lastQuizSetup => QuizSetup.fromStored(
        mode: _prefs.getString('last_quiz_mode'),
        direction: _prefs.getString('last_quiz_direction'),
        wordLimit: _prefs.getInt('last_quiz_word_limit'),
      );

  Future<void> saveQuizSetup(QuizSetup setup) async {
    await _prefs.setString('last_quiz_mode', setup.mode.name);
    await _prefs.setString('last_quiz_direction', setup.direction.name);
    await _prefs.setInt('last_quiz_word_limit', setup.wordLimit ?? 0);
  }

  Future<void> setLanguage(String code) async {
    final oldCode = _languageCode;
    _languageCode = code;
    await _prefs.setString('language_code', code);
    notifyListeners();
    AnalyticsService().logLanguageChanged(code);
    FcmService().updateLanguageTopic(code, oldCode: oldCode);
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    await _prefs.setBool('has_seen_onboarding', true);
    notifyListeners();
  }

  Future<void> saveReminderTime(int hour, int minute) async {
    await NotificationService().scheduleDailyReminder(hour: hour, minute: minute);
    notifyListeners();
  }

  String? getReminderTimeStr() {
    final hour = _prefs.getInt('reminder_hour');
    final minute = _prefs.getInt('reminder_minute');
    if (hour == null || minute == null) return null;
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  Future<void> cancelReminder() async {
    await NotificationService().cancelAll();
    notifyListeners();
  }
}
