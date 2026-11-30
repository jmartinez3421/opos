// Renderitzador Markdown inline propi (sense dependències) — docs/PLAN.md §2/§6.
// Gestiona **negreta** i *cursiva* i conserva els salts de línia (\n).
// No s'usa cap paquet de tercers: tot dibuixat en codi.

import 'package:material_ui/material_ui.dart';

List<InlineSpan> inlineSpans(String text, TextStyle base) {
  final spans = <InlineSpan>[];
  final buf = StringBuffer();
  var bold = false;
  var italic = false;

  void flush() {
    if (buf.isEmpty) return;
    spans.add(TextSpan(
      text: buf.toString(),
      style: base.copyWith(
        fontWeight: bold ? FontWeight.bold : base.fontWeight,
        fontStyle: italic ? FontStyle.italic : base.fontStyle,
      ),
    ));
    buf.clear();
  }

  var i = 0;
  while (i < text.length) {
    if (text.startsWith('**', i)) {
      flush();
      bold = !bold;
      i += 2;
      continue;
    }
    if (text[i] == '*') {
      flush();
      italic = !italic;
      i += 1;
      continue;
    }
    buf.write(text[i]);
    i++;
  }
  flush();
  return spans;
}

/// Text amb negreta/cursiva renderitzades (equivalent a Text.rich).
Widget mdText(String text, TextStyle style) => Text.rich(TextSpan(children: inlineSpans(text, style)));