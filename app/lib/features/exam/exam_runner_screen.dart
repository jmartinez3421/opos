// Execució d'un simulacre: temporitzador, navegació per preguntes, full de
// respostes i resultat amb repàs de fallades. La puntuació és PROVISIONAL.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/exam_models.dart';
import '../../core/sfx.dart';

class ExamRunnerScreen extends StatefulWidget {
  const ExamRunnerScreen({super.key, required this.appState, required this.exam});
  final AppState appState;
  final Exam exam;

  @override
  State<ExamRunnerScreen> createState() => _ExamRunnerScreenState();
}

class _ExamRunnerScreenState extends State<ExamRunnerScreen> {
  late final List<ExamQuestion> _questions;
  late final List<String?> _answers;
  int _index = 0;
  int _secondsLeft = ExamConfig.provisional.durationMinutes * 60;
  Timer? _timer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _questions = widget.exam.mainQuestions;
    _answers = List<String?>.filled(_questions.length, null);
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  void _tick(Timer t) {
    if (!mounted || _finished) return;
    setState(() => _secondsLeft--);
    if (_secondsLeft <= 0) _finish();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _mmss {
    final m = _secondsLeft ~/ 60;
    final s = _secondsLeft % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _select(String letter) {
    if (_finished) return;
    setState(() => _answers[_index] = letter);
    HapticFeedback.selectionClick();
  }

  void _go(int i) => setState(() => _index = i.clamp(0, _questions.length - 1));

  ExamResult _compute() => computeExamResult(_questions, _answers, ExamConfig.provisional);

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    Sfx.instance.complete();
    final result = _compute();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ExamResultScreen(exam: widget.exam, result: result),
      ),
    );
  }

  Future<bool> _confirmExit() async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Vols sortir del simulacre?'),
        content: const Text('Es perdrà el progrés d’aquest intent.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Continuar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sortir')),
        ],
      ),
    );
    return r ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    final scheme = Theme.of(context).colorScheme;
    final answered = _answers.where((a) => a != null).length;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _confirmExit();
        if (leave && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('${_index + 1}/${_questions.length}'),
          actions: [
            Center(
              child: Chip(
                avatar: Icon(Icons.timer, size: 18, color: _secondsLeft < 300 ? scheme.error : scheme.primary),
                label: Text(_mmss),
                visualDensity: VisualDensity.compact,
              ),
            ),
            IconButton(
              tooltip: 'Full de respostes',
              icon: const Icon(Icons.grid_view),
              onPressed: _showSheet,
            ),
            IconButton(
              tooltip: 'Acabar',
              icon: const Icon(Icons.check_circle),
              onPressed: _finish,
            ),
          ],
        ),
        body: Column(
          children: [
            LinearProgressIndicator(value: answered / _questions.length),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (q.reserve)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('PREGUNTA DE RESERVA',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.primary)),
                      ),
                    Text(q.text, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    for (final letter in ['a', 'b', 'c', 'd'])
                      _option(context, letter, q.options[letter] ?? ''),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _index == 0 ? null : () => _go(_index - 1),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Anterior'),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _index + 1 >= _questions.length ? _finish : () => _go(_index + 1),
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(_index + 1 >= _questions.length ? 'Acabar' : 'Següent'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(BuildContext context, String letter, String text) {
    final selected = _answers[_index] == letter;
    final scheme = Theme.of(context).colorScheme;
    final bg = selected ? scheme.primary : scheme.surfaceContainerHighest;
    final fg = selected ? scheme.onPrimary : scheme.onSurface;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _finished ? null : () => _select(letter),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? scheme.primary : scheme.outline),
          ),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? scheme.onPrimary : scheme.surfaceContainerHighest,
                  border: Border.all(color: selected ? scheme.onPrimary : scheme.outline),
                ),
                child: Text(letter.toUpperCase(),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: selected ? scheme.primary : scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        )),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: fg))),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 200.ms);
  }

  void _showSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(16),
          children: [
            Text('Full de respostes',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _questions.length; i++)
                  _sheetCell(context, i),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheetCell(BuildContext context, int i) {
    final scheme = Theme.of(context).colorScheme;
    final answered = _answers[i] != null;
    final current = i == _index;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        _go(i);
        Navigator.of(context).pop();
      },
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: answered ? scheme.primary : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: current ? scheme.error : scheme.outline, width: current ? 2 : 1),
        ),
        child: Text('${i + 1}',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: answered ? scheme.onPrimary : scheme.onSurface,
                  fontWeight: FontWeight.w700,
                )),
      ),
    );
  }
}

/// Resultat del simulacre amb repàs de fallades.
class ExamResultScreen extends StatelessWidget {
  const ExamResultScreen({super.key, required this.exam, required this.result});
  final Exam exam;
  final ExamResult result;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final failed = <ExamQuestion>[];
    for (var i = 0; i < exam.mainQuestions.length && i < result.answers.length; i++) {
      final q = exam.mainQuestions[i];
      if (result.answers[i] != q.correct) failed.add(q);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Resultat del simulacre')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Icon(result.passed ? Icons.verified : Icons.fact_check,
                size: 72, color: scheme.primary)
                .animate()
                .scale(begin: const Offset(0.6, 0.6), end: const Offset(1, 1), duration: 500.ms, curve: Curves.elasticOut),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text('${result.correct} / ${result.total}',
                style: Theme.of(context).textTheme.displaySmall),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              result.passed ? 'Simulacre superat (provisional)' : 'Simulacre no superat (provisional)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Stat(label: 'Encerts', value: '${result.correct}', color: scheme.primary),
              const SizedBox(width: 12),
              _Stat(label: 'Errors', value: '${result.wrong}', color: scheme.error),
              const SizedBox(width: 12),
              _Stat(label: 'En blanc', value: '${result.blank}', color: scheme.outline),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Nota provisional: ${result.rawScore.toStringAsFixed(2)} · '
              'penalització ${ExamConfig.provisional.penaltyPerWrong}/error',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 20),
          if (failed.isNotEmpty) ...[
            Text('Repàs de fallades (${failed.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (final q in failed) _FailedCard(q: q),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            child: const Text('Torna al camí'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w800)),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _FailedCard extends StatelessWidget {
  const _FailedCard({required this.q});
  final ExamQuestion q;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${q.n}. ${q.text}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Correcta: ${q.correct.toUpperCase()}) ${q.options[q.correct] ?? ''}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.primary)),
          ],
        ),
      ),
    );
  }
}