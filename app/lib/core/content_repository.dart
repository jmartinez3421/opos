// Càrrega del contingut validat des dels assets (app/assets/content/).
// El manifest.json llista les unitats; cada unitat es carrega sota demanda.

import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'models.dart';

class ContentRepository {
  final Map<String, Unit> _units = {};
  List<String> _order = [];

  /// Carrega el manifest i les unitats. Es pot cridar diverses vegades (idempotent).
  Future<void> loadAll() async {
    final manifestRaw = await rootBundle.loadString('assets/content/manifest.json');
    final manifest = jsonDecode(manifestRaw) as Map<String, dynamic>;
    final units = (manifest['units'] as List).cast<Map<String, dynamic>>();
    _order = units.map((u) => u['id'] as String).toList();
    for (final u in units) {
      final id = u['id'] as String;
      if (!_units.containsKey(id)) {
        _units[id] = await loadUnit(id);
      }
    }
  }

  Future<Unit> loadUnit(String id) async {
    final raw = await rootBundle.loadString('assets/content/$id.json');
    return Unit.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  List<Unit> get units => _order.map((id) => _units[id]).whereType<Unit>().toList();
  Unit? unit(String id) => _units[id];
  int get length => _units.length;
}