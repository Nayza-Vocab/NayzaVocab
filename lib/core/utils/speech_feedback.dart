import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/utils/audio_helper.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

/// Speaks [text] and tells the user when nothing can be heard: the sound is
/// off, or the device has no voice for the language.
void speakWithFeedback(BuildContext context, String text, {String? langCode}) {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;

  void showMessage(String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  if (AudioHelper().isMuted) {
    showMessage(l10n.soundIsOff);
    return;
  }

  AudioHelper().speak(
    text,
    langCode: langCode,
    onVoiceUnavailable: () => showMessage(l10n.voiceUnavailable),
  );
}
