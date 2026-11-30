import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/markdown.dart';
import '../../core/models.dart';
import '../class/class_entry_screen.dart';
import '../quiz/quiz_screen.dart';

/// Fase de lectura: targetes curtes, una idea per targeta, amb barra de progrés.
class CardReaderScreen extends StatefulWidget {
  const CardReaderScreen({super.key, required this.appState, required this.unit, required this.lesson});
  final AppState appState;
  final Unit unit;
  final Lesson lesson;

  @override
  State<CardReaderScreen> createState() => _CardReaderScreenState();
}

class _CardReaderScreenState extends State<CardReaderScreen> {
  final _controller = PageController();
  int _page = 0;

  int get _total => widget.lesson.cards.length;

  void _next() {
    if (_page + 1 >= _total) {
      _startQuiz();
      return;
    }
    _controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  List<Question> get _questions =>
      widget.unit.questions.where((q) => widget.lesson.questionIds.contains(q.id)).toList();

  void _startQuiz() {
    final questions = _questions;
    if (questions.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          title: 'Test',
          questions: questions,
          onFinish: (results) => widget.appState.completeLesson(widget.lesson, questions, results),
          onRetry: (failed) => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => QuizScreen(
                title: 'Repetició',
                questions: failed,
                onFinish: (r) => widget.appState.completeLesson(widget.lesson, failed, r),
                onNext: _goNextClass,
              ),
            ),
          ),
          onNext: _goNextClass,
        ),
      ),
    );
  }

  void _goNextClass() {
    final nav = Navigator.of(context);
    nav.popUntil((r) => r.isFirst);
    final next = widget.appState.nextLesson(widget.unit, widget.lesson);
    if (next != null) {
      nav.push(MaterialPageRoute<void>(
        builder: (_) => ClassEntryScreen(appState: widget.appState, unit: widget.unit, lesson: next),
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: (_page + 1) / _total),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text('Targeta ${_page + 1} de $_total',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.primary)),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              onPageChanged: (i) => setState(() => _page = i),
              itemCount: _total,
              itemBuilder: (context, i) => SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: mdText(widget.lesson.cards[i],
                        Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.5) ?? const TextStyle(fontSize: 18)),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _next,
                child: Text(_page + 1 >= _total ? 'Comença el test' : 'Següent'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}