import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nayza_vocab/core/widgets/nayza_bottom_bar.dart';
import 'package:nayza_vocab/core/services/notification_service.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:provider/provider.dart';

class MainScreen extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainScreen({
    super.key,
    required this.navigationShell,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
    NotificationService.pendingPayload.addListener(_openFromNotification);
    // Senior: Check notifications and request permissions after frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService().requestPermissions();
      _openFromNotification();
    });
  }

  @override
  void dispose() {
    NotificationService.pendingPayload.removeListener(_openFromNotification);
    super.dispose();
  }

  /// The reminder leads straight to practice: difficult words if there are
  /// any, otherwise the choice of sets.
  void _openFromNotification() {
    final payload = NotificationService.pendingPayload.value;
    if (payload == null || !mounted) return;

    NotificationService.pendingPayload.value = null;
    if (payload != NotificationService.dailyReminderPayload) return;

    final hasDifficultWords =
        context.read<VocabSetProvider>().getDifficultWords().isNotEmpty;
    context.pushNamed(
      hasDifficultWords ? 'difficult-words' : 'select-collections',
    );
  }

  void _onTap(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: NayzaBottomBar(
        currentIndex: widget.navigationShell.currentIndex,
        onTap: _onTap,
        onCentralTap: () => context.pushNamed('online-library'),
      ),
    );
  }
}
