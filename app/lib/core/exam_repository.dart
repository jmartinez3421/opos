// Càrrega dels simulacres (exàmens oficials) des dels assets.
// El manifest llista els exàmens; cada examen es carrega sota demanda.

import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'exam_models.dart';

class ExamRepository {
  final Map<String, Exam> _exams = {};
  List<String> _order = [];

  Future<void> loadAll() async {
    final raw = await rootBundle.loadString('assets/content/exams/manifest.json');
    final manifest = jsonDecode(raw) as Map<String, dynamic>;
    final exams = (manifest['exams'] as List).cast<Map<String, dynamic>>();
    _order = exams.map((e) => e['id'] as String).toList();
    for (final e in exams) {
      final id = e['id'] as String;
      if (!_exams.containsKey(id)) {
        _exams[id] = await loadExam(id);
      }
    }
  }

  Future<Exam> loadExam(String id) async {
    final raw = await rootBundle.loadString('assets/content/exams/$id.json');
    return Exam.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  List<Exam> get exams => _order.map((id) => _exams[id]).whereType<Exam>().toList();
  Exam? exam(String id) => _exams[id];
  int get length => _exams.length;
}