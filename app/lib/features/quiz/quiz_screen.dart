import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../data/test_lesson.dart';

/// Minitest: una pregunta per pantalla, resposta immediata amb explicació.
/// En encertar, l'opció s'il·lumina en verd amb un petit rebot i una vibració.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _questions = testLesson.questions;
  int _index = 0;
  int? _selected;
  bool _answered = false;
  int _score = 0;

  Question get _q => _questions[_index];

  void _select(int i) {
    if (_answered) return;
    setState(() {
      _selected = i;
      _answered = true;
      if (i == _q.correct) {
        _score++;
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    });
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      _showResult();
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _answered = false;
    });
  }

  void _showResult() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(score: _score, total: _questions.length),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Minitest · ${_index + 1}/${_questions.length}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: (_index + (_answered ? 1 : 0)) / _questions.length,
            ),
            const SizedBox(height: 24),
            Text(_q.stem,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ...List.generate(_q.options.length, (i) => _option(context, i)),
            const SizedBox(height: 20),
            if (_answered) ...[
              _Explanation(text: _q.explanation),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _next,
                child: Text(
                    _index + 1 >= _questions.length ? 'Veure el resultat' : 'Següent'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _option(BuildContext context, int i) {
    final isCorrect = i == _q.correct;
    final isSelected = i == _selected;
    final scheme = Theme.of(context).colorScheme;

    Color bg = scheme.surfaceContainerHighest;
    Color fg = scheme.onSurface;
    if (_answered) {
      if (isCorrect) {
        bg = scheme.primary;
        fg = scheme.onPrimary;
      } else if (isSelected) {
        bg = scheme.error;
        fg = scheme.onError;
      }
    }

    Widget tile = Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outline),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(_q.options[i],
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: fg)),
          ),
          if (_answered && isCorrect)
            Icon(Icons.check_circle, color: fg),
        ],
      ),
    );

    // Animació de resposta: rebot elèstic en encertar, sacsejada en fallar.
    if (_answered && isCorrect) {
      tile = tile.animate().scale(
            begin: const Offset(0.95, 0.95),
            end: const Offset(1, 1),
            duration: 450.ms,
            curve: Curves.elasticOut,
          );
    } else if (_answered && isSelected && !isCorrect) {
      tile = tile.animate().shake(duration: 400.ms);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _answered ? null : () => _select(i),
        child: tile,
      ),
    );
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    ).animate().moveY(begin: 20, end: 0, duration: 300.ms).fade(duration: 300.ms);
  }
}

/// Resultat del minitest (fase 1: senzill; les estrelles i el confeti arriben a la fase 4).
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.score, required this.total});

  final int score;
  final int total;

  @override
  Widget build(BuildContext context) {
    final passed = score * 2 >= total; // aprova amb el 50%+ (prova; 80% a la fase 3)
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(passed ? Icons.emoji_events : Icons.sentiment_satisfied,
                size: 72, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text('$score / $total',
                style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 8),
            Text(passed ? 'Minitest superat!' : 'Ara a provar-ho un altre cop',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: const Text('Torna al camí'),
            ),
          ],
        ),
      ),
    );
  }
}