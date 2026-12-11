import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/widgets/mute_button.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class MatchingGameAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MatchingGameAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppBar(
      title: Text(l10n.matchingGameTitle),
      centerTitle: true,
      actions: const [MuteButton(), SizedBox(width: 8)],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
