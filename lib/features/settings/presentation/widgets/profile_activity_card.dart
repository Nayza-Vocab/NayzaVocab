import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/services/study_activity_service.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class ProfileActivityCard extends StatefulWidget {
  const ProfileActivityCard({super.key});

  @override
  State<ProfileActivityCard> createState() => _ProfileActivityCardState();
}

class _ProfileActivityCardState extends State<ProfileActivityCard> {
  int _streak = 0;
  List<bool> _last7Days = List<bool>.filled(7, false);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final summary = await StudyActivityService().getSummary();
    if (!mounted) return;
    setState(() {
      _streak = summary.streak;
      _last7Days = summary.last7Days;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceNavy,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderNavy),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.dailyStreakTitle,
                style: const TextStyle(
                  color: AppTheme.textMain,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  const Icon(LucideIcons.flame, color: AppTheme.electricGold, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    l10n.streakDaysCount(_streak),
                    style: const TextStyle(
                      color: AppTheme.electricGold,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final day = now.subtract(Duration(days: 6 - index));
              final label = DateFormat.E(locale).format(day).substring(0, 2);
              final active = _last7Days[index];
              return Column(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: active
                          ? AppTheme.electricGold.withValues(alpha: 0.2)
                          : AppTheme.darkNavy,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: active ? AppTheme.electricGold : AppTheme.borderNavy,
                      ),
                    ),
                    child: Icon(
                      active ? LucideIcons.check : LucideIcons.minus,
                      size: 14,
                      color: active ? AppTheme.electricGold : AppTheme.textDim,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: const TextStyle(color: AppTheme.textDim, fontSize: 12),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
