import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/add_edit_word_dialog.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('edits a library word saved with a short language code', (tester) async {
    WordModel? saved;
    final word = WordModel(id: 'w', original: 'apple', translation: 'olma', langCode: 'en');

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              saved = await showDialog<WordModel>(
                context: context,
                builder: (_) => AddEditWordDialog(word: word, setId: 's'),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextFormField).first, '  pear ');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(saved?.original, 'pear');
    expect(saved?.langCode, 'en-US');
  });
}
