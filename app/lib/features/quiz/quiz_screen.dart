import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/markdown.dart';
import '../../core/models.dart';
import '../../core/progress_policy.dart';
import '../../core/sfx.dart';

typedef FinishCallback = Future<QuizOutcome> Function(List<bool> results);

/// Minitest genèric: una pregunta per pantalla, resposta immediata amb explicació.
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.title,
    required this.questions,
    required this.onFinish,
    this.isReview = false,
    this.resultMessage,
    this.onRetry,
    this.onNext,
  });
  final String title;
  final List<Question> questions;
  final FinishCallback onFinish;
  final bool isReview;
  final String? resultMessage;
  final void Function(List<Question> failed)? onRetry;
  final VoidCallback? onNext;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int? _selected;
  bool _answered = false;
  int _correct = 0;
  final List<bool> _results = [];

  Question get _q => widget.questions[_index];

  void _select(int i) {
    if (_answered) return;
    setState(() {
      _selected = i;
      _answered = true;
      final ok = i == _q.correct;
      _results.add(ok);
      if (ok) {
        _correct++;
        HapticFeedback.mediumImpact();
        Sfx.instance.correct();
      } else {
        HapticFeedback.lightImpact();
        Sfx.instance.wrong();
      }
    });
  }

  Future<void> _next() async {
    if (_index + 1 >= widget.questions.length) {
      Sfx.instance.complete();
      final res = await widget.onFinish(List.unmodifiable(_results));
      if (!mounted) return;
      final failed = <Question>[];
      for (var i = 0; i < widget.questions.length && i < _results.length; i++) {
        if (!_results[i]) failed.add(widget.questions[i]);
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResultScreen(
            correct: _correct,
            total: widget.questions.length,
            stars: res.stars,
            passed: res.passed,
            isReview: widget.isReview,
            message: widget.resultMessage,
            onRetry: failed.isEmpty ? null : () => widget.onRetry?.call(failed),
            onNext: widget.onNext,
          ),
        ),
      );
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _answered = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.title} · ${_index + 1}/${widget.questions.length}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: (_index + (_answered ? 1 : 0)) / widget.questions.length),
            const SizedBox(height: 24),
            Text(_q.stem, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            for (var i = 0; i < _q.options.length; i++) _option(context, i),
            const SizedBox(height: 20),
            if (_answered) ...[
              _Explanation(text: _q.explanation),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _next,
                child: Text(_index + 1 >= widget.questions.length ? 'Veure el resultat' : 'Següent'),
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
          Expanded(child: Text(_q.options[i], style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: fg))),
          if (_answered && isCorrect) Icon(Icons.check_circle, color: fg),
        ],
      ),
    );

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
      child: mdText(text, Theme.of(context).textTheme.bodyMedium!),
    ).animate().moveY(begin: 20, end: 0, duration: 300.ms).fade(duration: 300.ms);
  }
}

/// Resultat del minitest o del repàs de fi de tema.
class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.correct,
    required this.total,
    required this.stars,
    required this.passed,
    required this.isReview,
    this.message,
    this.onRetry,
    this.onNext,
  });
  final int correct;
  final int total;
  final int stars;
  final bool passed;
  final bool isReview;
  final String? message;
  final VoidCallback? onRetry;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isReview ? (passed ? Icons.verified : Icons.rate_review) : (passed ? Icons.emoji_events : Icons.sentiment_satisfied),
                size: 72, color: scheme.primary)
                .animate()
                .scale(begin: const Offset(0.6, 0.6), end: const Offset(1, 1), duration: 500.ms, curve: Curves.elasticOut),
            const SizedBox(height: 16),
            if (!isReview)
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var s = 0; s < 3; s++)
                  Icon(Icons.star, size: 32, color: s < stars ? Colors.amber : Colors.grey.shade400)
                      .animate(delay: (s * 150).ms)
                      .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1), duration: 300.ms, curve: Curves.elasticOut),
              ]),
            const SizedBox(height: 8),
            Text('$correct / $total', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 8),
            Text(
              message ??
                  (isReview
                      ? (passed ? 'Repàs superat! Tema següent desbloquejat.' : 'Repàs no superat (cal 80%).')
                      : (passed ? 'Minitest superat!' : 'Ara a provar-ho un altre cop')),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            if (onRetry != null) ...[
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Repetir errors'),
              ),
              const SizedBox(height: 8),
            ],
            FilledButton(
              onPressed: onNext ?? () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: Text(onNext != null ? 'Següent classe' : 'Torna al camí'),
            ),
          ],
        ),
      ),
    );
  }
}