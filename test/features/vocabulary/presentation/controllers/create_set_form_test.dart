import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/controllers/create_set_form.dart';

void main() {
  // Text controllers and focus nodes need the Flutter binding.
  TestWidgetsFlutterBinding.ensureInitialized();

  late CreateSetForm form;

  setUp(() => form = CreateSetForm());
  tearDown(() => form.dispose());

  test('starts empty', () {
    expect(form.rows, hasLength(3));
    expect(form.hasContent, isFalse);
    expect(form.wordCount, 0);
  });

  test('counts complete and incomplete rows and notifies while typing', () {
    int notifications = 0;
    form.addListener(() => notifications++);

    form.rows[0].original.text = 'apple';
    expect(form.hasContent, isTrue);
    expect(form.incompleteCount, 1);
    expect(form.firstIncompleteIndex, 0);

    form.rows[0].translation.text = 'olma';
    expect(form.incompleteCount, 0);
    expect(form.wordCount, 1);
    expect(notifications, 2);

    final word = form.toWords('en-US').single;
    expect(word.original, 'apple');
    expect(word.langCode, 'en-US');
  });

  testWidgets('pasted words replace only the empty rows', (tester) async {
    form.rows[1].original.text = 'pear';
    form.addPairs(const [MapEntry('a', '1'), MapEntry('b', '2')]);
    await tester.pump();

    expect(form.rows.map((r) => r.original.text), ['pear', 'a', 'b']);
  });

  testWidgets('the last row cannot be removed', (tester) async {
    while (form.rows.length > 1) {
      form.removeRow(form.rows.last);
    }
    form.removeRow(form.rows.single);
    await tester.pump();

    expect(form.rows, hasLength(1));
  });
}
