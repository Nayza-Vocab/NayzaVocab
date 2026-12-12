import 'package:shared_preferences/shared_preferences.dart';

/// Persists daily quiz activity in [SharedPreferences] to compute streaks
/// and 7-day activity indicators.
class StudyActivityService {
  static final StudyActivityService _instance = StudyActivityService._internal();
  factory StudyActivityService() => _instance;
  StudyActivityService._internal();

  static const _keyDays = 'study_activity_days';

  static String _formatDay(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Future<void> recordToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _formatDay(DateTime.now());
    final days = (prefs.getStringList(_keyDays) ?? <String>[]).toSet()..add(today);
    final sorted = days.toList()..sort();
    final trimmed = sorted.length > 60 ? sorted.sublist(sorted.length - 60) : sorted;
    await prefs.setStringList(_keyDays, trimmed);
  }

  Future<({int streak, List<bool> last7Days})> getSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final days = (prefs.getStringList(_keyDays) ?? <String>[]).toSet();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final last7 = List<bool>.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      return days.contains(_formatDay(day));
    });

    int streak = 0;
    var cursor = days.contains(_formatDay(today))
        ? today
        : today.subtract(const Duration(days: 1));
    while (days.contains(_formatDay(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return (streak: streak, last7Days: last7);
  }
}
