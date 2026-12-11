import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/utils/audio_helper.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

/// Speaks [text] and tells the user when the device has no voice for it,
/// instead of reading the word with an English accent.
void speakWithFeedback(BuildContext context, String text, {String? langCode}) {
  final messenger = ScaffoldMessenger.of(context);
  final message = AppLocalizations.of(context)!.voiceUnavailable;

  AudioHelper().speak(
    text,
    langCode: langCode,
    onVoiceUnavailable: () {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    },
  );
}
