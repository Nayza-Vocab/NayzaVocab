import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/features/settings/presentation/provider/settings_provider.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

/// AppBar button that turns all app sounds on or off.
class MuteButton extends StatelessWidget {
  const MuteButton({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final l10n = AppLocalizations.of(context)!;

    return IconButton(
      onPressed: settings.toggleMute,
      tooltip: settings.isMuted ? l10n.muteOn : l10n.muteOff,
      icon: Icon(
        settings.isMuted ? LucideIcons.volumeX : LucideIcons.volume2,
        color: settings.isMuted ? AppTheme.error : AppTheme.electricGold,
      ),
    );
  }
}
