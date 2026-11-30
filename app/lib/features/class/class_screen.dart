import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/markdown.dart';
import '../../core/models.dart';
import '../../core/progress.dart';
import '../../core/progress_policy.dart';
import '../../core/sfx.dart';

/// Una classe completa: lectura per targetes -> test -> resultat, amb estat
/// persistet per poder sortir i retomar on es va deixar.
class ClassScreen extends StatefulWidget {
  const ClassScreen({super.key, required this.appState, required this.unit, required this.lesson});
  final AppState appState;
  final Unit unit;
  final Lesson lesson;

  @override
  State<ClassScreen> createState() => _ClassScreenState();
}

class _ClassScreenState extends State<ClassScreen> {
  late ClassSession _s;
  final _pc = PageController();
  int _card = 0;

  @override
  void initState() {
    super.initState();
    _s = widget.appState.startOrResume(widget.lesson, widget.lesson.questionIds.length);
    _card = _s.cardIndex.clamp(0, widget.lesson.cards.length - 1);
    if (_s.phase == 'reading' && _s.cardIndex != _card) _s.cardIndex = _card;
    _markRead(_card);
  }

  void _markRead(int i) {
    if (!_s.cardsRead.contains(i)) {
      _s.cardsRead.add(i);
      widget.appState.saveSession(_s);
    }
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  List<Question> get _questions {
    final ids = _s.retryQuestionIds ?? widget.lesson.questionIds;
    return ids.map((id) => widget.unit.questions.firstWhere((q) => q.id == id)).toList();
  }

  Future<void> _save() => widget.appState.saveSession(_s);

  Future<void> _exit() async {
    await _save();
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<bool> _confirmExit() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Vols sortir de la classe?'),
        content: const Text('El progrés es guardarà'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Continuar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sortir')),
        ],
      ),
    );
    if (ok == true) await _exit();
    return false; // sempre interceptem el back del sistema
  }

  // ---- Lectura ----
  void _goCard(int i) {
    setState(() {
      _card = i.clamp(0, widget.lesson.cards.length - 1);
      _s.cardIndex = _card;
      _s.phase = 'reading';
    });
    _markRead(_card);
    _pc.animateToPage(_card, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    _save();
  }

  void _startTest() {
    setState(() {
      _s.phase = 'test';
      if (_s.qIndex >= _s.answers.length) _s.qIndex = 0;
    });
    _save();
  }

  void _backToTheory() {
    setState(() => _s.phase = 'reading');
    _save();
  }

  // ---- Test ----
  void _select(int i) {
    final qs = _questions;
    if (_s.answers[_s.qIndex] != null) return;
    setState(() {
      _s.answers[_s.qIndex] = i;
      final ok = i == qs[_s.qIndex].correct;
      if (ok) {
        HapticFeedback.mediumImpact();
        Sfx.instance.correct();
      } else {
        HapticFeedback.lightImpact();
        Sfx.instance.wrong();
      }
    });
    _save();
  }

  void _jumpQ(int i) {
    setState(() => _s.qIndex = i);
    _save();
  }

  /// Avança a la següent pregunta sense respondre; si no en queden, acaba.
  void _skip() {
    final n = _s.answers.length;
    for (var step = 1; step <= n; step++) {
      final idx = (_s.qIndex + step) % n;
      if (_s.answers[idx] == null) {
        _jumpQ(idx);
        return;
      }
    }
    _finish();
  }

  void _nextQ() {
    final n = _s.answers.length;
    for (var step = 1; step <= n; step++) {
      final idx = (_s.qIndex + step) % n;
      if (_s.answers[idx] == null) {
        _jumpQ(idx);
        return;
      }
    }
    _finish();
  }

  Future<void> _finish() async {
    final qs = _questions;
    final results = List<bool>.generate(qs.length, (i) => _s.answers[i] != null && _s.answers[i] == qs[i].correct);
    Sfx.instance.complete();
    if (_s.retryQuestionIds != null) {
      await widget.appState.completeRetry(qs, results);
    } else {
      await widget.appState.completeLesson(widget.lesson, qs, results);
    }
    if (!mounted) return;
    setState(() {
      _s.phase = 'result';
      _s.finished = true;
    });
    await _save();
  }

  int _correctCount() {
    final qs = _questions;
    var c = 0;
    for (var i = 0; i < qs.length; i++) {
      if (_s.answers[i] != null && _s.answers[i] == qs[i].correct) c++;
    }
    return c;
  }

  void _retryErrors() {
    final qs = _questions;
    final failed = <String>[];
    for (var i = 0; i < qs.length; i++) {
      if (_s.answers[i] == null || _s.answers[i] != qs[i].correct) failed.add(qs[i].id);
    }
    if (failed.isEmpty) return;
    setState(() {
      _s.retryQuestionIds = failed;
      _s.answers = List<int?>.filled(failed.length, null);
      _s.qIndex = 0;
      _s.phase = 'test';
      _s.finished = false;
    });
    _save();
  }

  void _nextClass() {
    Navigator.of(context).popUntil((r) => r.isFirst);
    final next = widget.appState.nextLesson(widget.unit, widget.lesson);
    if (next != null) {
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ClassScreen(appState: widget.appState, unit: widget.unit, lesson: next),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Sortir',
            onPressed: _confirmExit,
          ),
          title: Text(widget.lesson.title),
        ),
        body: switch (_s.phase) {
          'reading' => _buildReading(context),
          'test' => _buildTest(context),
          _ => _buildResult(context),
        },
      ),
    );
  }

  /// Renderitza una targeta: si comença amb un títol en negreta (`**Títol**` i
  /// línia en blanc), el mostra com a capçalera; si no, el text sencer.
  Widget _cardContent(BuildContext context, String card) {
    final base = Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.5) ??
        const TextStyle(fontSize: 18);
    final m = RegExp(r'^\*\*([^*]+)\*\*\s*\n+(.*)$', dotAll: true).firstMatch(card);
    if (m != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            m.group(1)!,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800, height: 1.25),
          ),
          const SizedBox(height: 12),
          mdText(m.group(2)!.trim(), base),
        ],
      );
    }
    return mdText(card, base);
  }

  Widget _buildReading(BuildContext context) {
    final total = widget.lesson.cards.length;
    return Column(
      children: [
        const SizedBox(height: 8),
        Center(
          child: Text('Targeta ${_card + 1} de $total',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).colorScheme.primary)),
        ),
        _Dots(
          count: total,
          index: _card,
          onTap: _goCard,
          painted: List<bool>.generate(total, (i) => _s.cardsRead.contains(i)),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pc,
            onPageChanged: (i) {
              setState(() {
                _card = i;
                _s.cardIndex = i;
                _s.phase = 'reading';
              });
              _markRead(i);
            },
            itemCount: total,
            itemBuilder: (context, i) => SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: _cardContent(context, widget.lesson.cards[i]),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _card == 0 ? null : () => _goCard(_card - 1),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Enrere'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: _card + 1 >= total ? _startTest : () => _goCard(_card + 1),
                  child: Text(_card + 1 >= total ? 'Comença el test' : 'Següent'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTest(BuildContext context) {
    final qs = _questions;
    final q = qs[_s.qIndex];
    final answered = _s.answers[_s.qIndex] != null;
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('Pregunta ${_s.qIndex + 1} de ${qs.length}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.primary)),
              const Spacer(),
              TextButton.icon(
                onPressed: _backToTheory,
                icon: const Icon(Icons.menu_book, size: 18),
                label: const Text('Tornar a la teoria'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Dots(
            count: qs.length,
            index: _s.qIndex,
            answered: _s.answers,
            correct: () => qs.map((x) => x.correct).toList(),
            onTap: _jumpQ,
          ),
          const SizedBox(height: 12),
          Text(q.stem, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          for (var i = 0; i < q.options.length; i++) _option(context, i, answered),
          const SizedBox(height: 12),
          if (answered) _Explanation(text: q.explanation),
          const SizedBox(height: 12),
          Row(
            children: [
              if (!answered)
                Expanded(
                  child: OutlinedButton(
                    onPressed: _skip,
                    child: const Text('Saltar'),
                  ),
                ),
              if (!answered) const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: answered ? _nextQ : null,
                  child: const Text('Següent'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _option(BuildContext context, int i, bool answered) {
    final q = _questions[_s.qIndex];
    final isCorrect = i == q.correct;
    final isSelected = _s.answers[_s.qIndex] == i;
    final scheme = Theme.of(context).colorScheme;
    Color bg = scheme.surfaceContainerHighest;
    Color fg = scheme.onSurface;
    if (answered) {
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
          Expanded(child: Text(q.options[i], style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: fg))),
          if (answered && isCorrect) Icon(Icons.check_circle, color: fg),
        ],
      ),
    );
    if (answered && isCorrect) {
      tile = tile.animate().scale(
            begin: const Offset(0.95, 0.95),
            end: const Offset(1, 1),
            duration: 450.ms,
            curve: Curves.elasticOut,
          );
    } else if (answered && isSelected && !isCorrect) {
      tile = tile.animate().shake(duration: 400.ms);
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: answered ? null : () => _select(i),
        child: tile,
      ),
    );
  }

  Widget _buildResult(BuildContext context) {
    final total = _s.answers.length;
    final correct = _correctCount();
    final passed = isPassed(correct, total);
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(passed ? Icons.emoji_events : Icons.sentiment_satisfied, size: 72, color: scheme.primary)
                .animate()
                .scale(begin: const Offset(0.6, 0.6), end: const Offset(1, 1), duration: 500.ms, curve: Curves.elasticOut),
            const SizedBox(height: 12),
            Text('$correct / $total', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 4),
            Text('${widget.appState.progress.xp} XP · racha ${widget.appState.progress.streakCurrent}',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            if (correct < total)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _retryErrors,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Repetir errors'),
                ),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                onPressed: _backToTheory,
                child: const Text('Tornar a la classe'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _nextClass,
                child: const Text('Següent classe'),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: const Text('Inici'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index, required this.onTap, this.answered, this.correct, this.painted});
  final int count;
  final int index;
  final ValueChanged<int> onTap;
  final List<int?>? answered;
  final List<int>? Function()? correct;
  final List<bool>? painted;

  Color _segColor(BuildContext context, int i) {
    final scheme = Theme.of(context).colorScheme;
    if (painted != null) {
      return (i < painted!.length && painted![i]) ? scheme.primary : scheme.outlineVariant;
    }
    final ans = answered;
    final cor = correct?.call();
    if (ans != null && i < ans.length && ans[i] != null) {
      final ok = cor != null && i < cor.length && ans[i] == cor[i];
      return ok ? scheme.primary : scheme.error;
    }
    return i == index ? scheme.primary : scheme.outlineVariant;
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < count; i++) {
      if (i > 0) children.add(const SizedBox(width: 4));
      children.add(Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTap(i),
          child: SizedBox(
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: i == index ? 12 : 8,
                decoration: BoxDecoration(
                  color: _segColor(context, i),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ),
      ));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(children: children),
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