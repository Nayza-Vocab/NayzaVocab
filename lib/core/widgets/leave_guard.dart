import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

/// Asks before the user leaves a screen with unfinished work.
class LeaveGuard extends StatelessWidget {
  /// Checked at the moment of leaving; false lets the user go right away.
  final bool Function() shouldConfirm;
  final String message;
  final Widget child;

  const LeaveGuard({
    super.key,
    required this.shouldConfirm,
    required this.message,
    required this.child,
  });

  Future<void> _handlePop(BuildContext context) async {
    final navigator = Navigator.of(context);
    if (shouldConfirm() && !await _confirm(context)) return;
    if (navigator.mounted && navigator.canPop()) navigator.pop();
  }

  Future<bool> _confirm(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceNavy,
        title: Text(
          l10n.leaveTitle,
          style: const TextStyle(color: AppTheme.textMain),
        ),
        content: Text(message, style: const TextStyle(color: AppTheme.textDim)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.leave, style: const TextStyle(color: AppTheme.error)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.stay),
          ),
        ],
      ),
    );
    return shouldLeave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handlePop(context);
      },
      child: child,
    );
  }
}
