// Tests del renderitzador Markdown propi: negreta/cursiva i, sobretot, el
// trencament de llistes aplanades ("- A - B") en línies separades.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opos/core/markdown.dart';

String _render(String src) {
  final spans = inlineSpans(src, const TextStyle());
  return spans.map((s) => (s as TextSpan).text ?? '').join();
}

void main() {
  group('llistes aplanades', () {
    test('separa els ítems en línies', () {
      final out = _render('- **A:** u - **B:** dos - **C:** tres');
      expect(out, contains('\n- '));
      expect(out.split('\n').where((l) => l.startsWith('- ')).length, 3);
    });

    test('conserva el guionet aïllat d’una frase', () {
      expect(_render('posar - treure'), 'posar - treure');
    });

    test('respecta els salts de línia existents', () {
      final out = _render('línia 1\nlínia 2');
      expect(out, 'línia 1\nlínia 2');
    });
  });

  group('negreta i cursiva', () {
    test('no deixa asteriscs', () {
      final out = _render('**negreta** i *cursiva*');
      expect(out.contains('*'), isFalse);
      expect(out, 'negreta i cursiva');
    });
  });
}