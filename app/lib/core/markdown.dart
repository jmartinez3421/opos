// Renderitzador Markdown inline propi (sense dependències) — docs/PLAN.md §2/§6.
// Gestiona **negreta** i *cursiva* i conserva els salts de línia (\n).
// El contingut ve d'un Markdown on les llistes sovint queden aplanades en una
// sola línia amb " - " com a separador; aquí les tornem a trencar en línies.
// No s'usa cap paquet de tercers: tot dibuixat en codi.

import 'package:material_ui/material_ui.dart';

/// Trenca les llistes aplanades ("- A - B - C") en línies separades.
/// Només ho fa quan sembla una llista (comença per "-" o té 2+ separadors),
/// per no trencar frases que continguin un guionet aïllat.
String _expandLists(String text) {
  if (!text.contains(' - ')) return text;
  final lines = text.split('\n');
  final out = StringBuffer();
  for (var li = 0; li < lines.length; li++) {
    final line = lines[li];
    if (line.contains(' - ')) {
      final parts = line.split(' - ');
      final looksLikeList = line.trimLeft().startsWith('-') || parts.length >= 3;
      if (looksLikeList && parts.length > 1) {
        out.write(parts.first);
        for (final p in parts.skip(1)) {
          out.write('\n- ');
          out.write(p);
        }
      } else {
        out.write(line);
      }
    } else {
      out.write(line);
    }
    if (li < lines.length - 1) out.write('\n');
  }
  return out.toString();
}

List<InlineSpan> inlineSpans(String rawText, TextStyle base) {
  final text = _expandLists(rawText);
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