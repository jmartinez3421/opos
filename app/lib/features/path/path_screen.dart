// Pantalla principal: un camí continu en zigzag (estil Duolingo, identitat
// pròpia). Cada tema és un tram del camí, separat per una capçalera a tota
// amplada; cada classe (i el repàs de fi) és un node circular 3D.
//
// Tot l'estat (bloquejada / disponible / completada, classe actual) ve d'un únic
// lloc: core/path_model.dart. La UI només el llegeix.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/path_model.dart';
import '../../core/sfx.dart';
import '../exam/exam_list_screen.dart';
import '../review/repaso_screen.dart';
import '../review/review_screen.dart';
import '../settings/settings_screen.dart';
import '../stats/stats_screen.dart';
import 'lesson_node.dart';
import 'lesson_sheet.dart';
import 'path_theme.dart';

const double _kSepHeight = 72;
const double _kStroke = 22;

class PathScreen extends StatefulWidget {
  const PathScreen({super.key, required this.appState, required this.routeObserver});
  final AppState appState;
  final RouteObserver<ModalRoute<void>> routeObserver;

  @override
  State<PathScreen> createState() => _PathScreenState();
}

class _PathScreenState extends State<PathScreen> with RouteAware, TickerProviderStateMixin {
  final _scroll = ScrollController();
  final _currentKey = GlobalKey();
  late final AnimationController _fill;
  String? _lastCurrentStep;
  String? _highlight;
  int _lastFrontier = -1;
  bool _showFab = false;
  Timer? _highlightTimer;

  AppState get appState => widget.appState;
  bool get _reduce => appState.progress.reduceAnimations;

  @override
  void initState() {
    super.initState();
    _fill = AnimationController(vsync: this, duration: const Duration(milliseconds: 700), value: 1);
    _lastCurrentStep = _currentStepId(appState.path);
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureCurrentVisible(animate: false));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) {
      widget.routeObserver.unsubscribe(this);
      widget.routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    widget.routeObserver.unsubscribe(this);
    _scroll.removeListener(_onScroll);
    _highlightTimer?.cancel();
    _fill.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ---- Estat actual ----

  String? _currentStepId(PathModel m) {
    final cl = m.currentLesson;
    if (cl != null) return 'lesson:${cl.lesson.id}';
    final cr = m.currentReview;
    if (cr != null) return 'review:${cr.unit.id}';
    return null;
  }

  // ---- Desplaçament ----

  void _onScroll() {
    final visible = _isCurrentVisible();
    if (visible != _showFab && mounted) setState(() => _showFab = !visible);
  }

  bool _isCurrentVisible() {
    final ctx = _currentKey.currentContext;
    if (ctx == null) return true;
    final box = ctx.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return true;
    final top = box.localToGlobal(Offset.zero).dy;
    final h = MediaQuery.sizeOf(context).height;
    return top > 80 && top < h - 120;
  }

  void _ensureCurrentVisible({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _currentKey.currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        duration: animate && !_reduce ? const Duration(milliseconds: 550) : Duration.zero,
        curve: Curves.easeInOut,
      );
    });
  }

  // ---- Tornar al camí ----

  @override
  void didPopNext() => _onReturn();

  void _onReturn() {
    if (!mounted) return;
    final model = appState.path;
    final currentStep = _currentStepId(model);
    final pending = appState.consumePendingUnlock();
    final changed = currentStep != _lastCurrentStep;
    _lastCurrentStep = currentStep;

    final highlight = pending != null ? 'lesson:$pending' : (changed ? currentStep : null);
    if (highlight != null && !_reduce) {
      setState(() => _highlight = highlight);
      Sfx.instance.unlock();
      _highlightTimer?.cancel();
      _highlightTimer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => _highlight = null);
      });
    }
    // Rebliment animat del tram nou.
    if (changed && !_reduce) {
      _fill
        ..value = 0
        ..forward();
    }
    _ensureCurrentVisible(animate: true);
  }

  // ---- Accions ----

  void _onTapLesson(LessonNode node) {
    if (node.isLocked) {
      _lockedNotice();
      return;
    }
    showLessonSheet(context, appState, node);
  }

  void _onTapReview(ReviewNode review) {
    if (review.isLocked) {
      _lockedNotice();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ReviewScreen(appState: appState, unit: review.unit)),
    );
  }

  void _lockedNotice() {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Completa la classe anterior'),
        duration: Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _debugClear() async {
    await appState.resetProgress();
    if (!mounted) return;
    setState(() {
      _highlight = null;
      _lastFrontier = -1;
      _lastCurrentStep = _currentStepId(appState.path);
      _fill.value = 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Progrés esborrat (debug)')),
    );
  }

  // ---- Layout ----

  _Layout _computeLayout(double width, PathModel model, String? currentStep) {
    final rows = <_RowSpec>[];
    final points = <Offset>[];
    final indexByKey = <String, int>{};
    var y = 0.0;
    var step = 0;
    var lastCompleted = -1;

    for (final island in model.islands) {
      rows.add(_RowSpec.separator(island, _kSepHeight));
      y += _kSepHeight;
      for (final node in island.nodes) {
        final idx = step++;
        final dx = pathDx(idx, width);
        points.add(Offset(width / 2 + dx, y + kRowHeight / 2));
        indexByKey['lesson:${node.lesson.id}'] = idx;
        rows.add(_RowSpec.lesson(node, kRowHeight, dx, idx, island.index));
        if (node.isCompleted) lastCompleted = idx;
        y += kRowHeight;
      }
      final ridx = step++;
      final rdx = pathDx(ridx, width);
      points.add(Offset(width / 2 + rdx, y + kRowHeight / 2));
      indexByKey['review:${island.unit.id}'] = ridx;
      rows.add(_RowSpec.review(island.review, kRowHeight, rdx, ridx));
      if (island.review.isCompleted) lastCompleted = ridx;
      y += kRowHeight;
    }

    var frontier = currentStep != null ? (indexByKey[currentStep] ?? -1) : -1;
    if (frontier < 0) frontier = lastCompleted;
    return _Layout(rows: rows, points: points, frontier: frontier);
  }

  @override
  Widget build(BuildContext context) {
    final model = appState.path;
    final currentStep = _currentStepId(model);
    final scheme = Theme.of(context).colorScheme;
    final title = model.currentIsland?.unit.title ?? 'El teu camí';

    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (appState.progress.streakCurrent > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Center(
                child: Row(children: [
                  const Icon(Icons.local_fire_department, color: Colors.deepOrange, size: 20),
                  Text('${appState.progress.streakCurrent}'),
                ]),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Center(
              child: Chip(
                avatar: const Icon(Icons.bolt, size: 18),
                label: Text('${appState.progress.xp} XP'),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Simulacres',
            icon: const Icon(Icons.fact_check),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => ExamListScreen(appState: appState)),
            ),
          ),
          IconButton(
            tooltip: 'Estadístiques',
            icon: const Icon(Icons.bar_chart),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => StatsScreen(appState: appState)),
            ),
          ),
          IconButton(
            tooltip: 'Ajustos',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SettingsScreen(appState: appState)),
            ),
          ),
          if (kDebugMode)
            IconButton(
              tooltip: 'Esborrar progrés (debug)',
              icon: const Icon(Icons.delete_sweep),
              onPressed: _debugClear,
            ),
        ],
      ),
      floatingActionButton: _showFab
          ? FloatingActionButton(
              tooltip: 'Anar a la classe actual',
              onPressed: () => _ensureCurrentVisible(animate: true),
              child: const Icon(Icons.arrow_upward),
            )
          : null,
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 96),
        children: [
          _RepasoChip(appState: appState),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final layout = _computeLayout(width, model, currentStep);
              if (layout.frontier != _lastFrontier) {
                _lastFrontier = layout.frontier;
                if (layout.frontier < 0) _fill.value = 1;
              }
              return Stack(
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _fill,
                        builder: (context, _) => CustomPaint(
                          painter: ContinuousPathPainter(
                            points: layout.points,
                            frontier: layout.frontier,
                            fill: _fill.value,
                            baseColor: scheme.outlineVariant,
                            color: scheme.primary,
                            strokeWidth: _kStroke,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      for (final row in layout.rows)
                        if (row.isSeparator)
                          _Separator(island: row.island!, palette: paletteFor(row.island!.index))
                        else
                          SizedBox(
                            height: kRowHeight,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Transform.translate(
                                  offset: Offset(row.dx, 0),
                                  child: row.node != null
                                      ? LessonNodeView(
                                          key: currentStep == 'lesson:${row.node!.lesson.id}' ? _currentKey : null,
                                          node: row.node!,
                                          palette: paletteFor(row.islandIndex!),
                                          isCurrent: currentStep == 'lesson:${row.node!.lesson.id}',
                                          highlight: _highlight == 'lesson:${row.node!.lesson.id}',
                                          reduce: _reduce,
                                          onTap: () => _onTapLesson(row.node!),
                                        )
                                      : ReviewNodeView(
                                          key: currentStep == 'review:${row.review!.unit.id}' ? _currentKey : null,
                                          review: row.review!,
                                          palette: paletteFor(row.islandIndex!),
                                          isCurrent: currentStep == 'review:${row.review!.unit.id}',
                                          highlight: _highlight == 'review:${row.review!.unit.id}',
                                          reduce: _reduce,
                                          onTap: () => _onTapReview(row.review!),
                                        ),
                                ),
                              ],
                            ),
                          ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Capçalera de tema a tota amplada (no és una caixa: només text sobre el fons).
class _Separator extends StatelessWidget {
  const _Separator({required this.island, required this.palette});
  final Island island;
  final IslandPalette palette;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final locked = !island.unlocked;
    return Container(
      height: _kSepHeight,
      width: double.infinity,
      color: scheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: locked ? scheme.outlineVariant : palette.accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              island.unit.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${island.completedCount}/${island.total} classes',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: locked ? scheme.onSurfaceVariant : palette.accentDark,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

/// Accés compacte al repàs espaciat (primer element de la llista, sense caixa).
class _RepasoChip extends StatelessWidget {
  const _RepasoChip({required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final due = appState.dueCount;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => RepasoScreen(appState: appState)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.replay_circle_filled, size: 20, color: scheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                due > 0 ? 'Repàs: $due preguntes per avui' : 'Repàs al dia',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const Icon(Icons.chevron_right, size: 20),
          ],
        ),
      ),
    );
  }
}

class _Layout {
  const _Layout({required this.rows, required this.points, required this.frontier});
  final List<_RowSpec> rows;
  final List<Offset> points;
  final int frontier;
}

class _RowSpec {
  const _RowSpec({
    required this.height,
    required this.dx,
    required this.isSeparator,
    this.island,
    this.islandIndex,
    this.node,
    this.review,
    this.stepIndex,
  });

  factory _RowSpec.separator(Island island, double height) =>
      _RowSpec(height: height, dx: 0, isSeparator: true, island: island, islandIndex: island.index);

  factory _RowSpec.lesson(LessonNode node, double height, double dx, int stepIndex, int islandIndex) => _RowSpec(
        height: height,
        dx: dx,
        isSeparator: false,
        node: node,
        islandIndex: islandIndex,
        stepIndex: stepIndex,
      );

  factory _RowSpec.review(ReviewNode review, double height, double dx, int stepIndex) => _RowSpec(
        height: height,
        dx: dx,
        isSeparator: false,
        review: review,
        islandIndex: review.islandIndex,
        stepIndex: stepIndex,
      );

  final double height;
  final double dx;
  final bool isSeparator;
  final Island? island;
  final int? islandIndex;
  final LessonNode? node;
  final ReviewNode? review;
  final int? stepIndex;
}