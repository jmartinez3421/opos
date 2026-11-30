// Nodes del camí: botons circulars grans amb aspecte 3D (vora inferior fosca que
// enfonsa en prémer), icon a dins i animacions de pols i desbloqueig.
//
// Estats: completada (✓), disponible (número o icona) i bloquejada (candau).
// El node actual destaca amb una etiqueta "COMENÇA" a sobre i un pols suau.

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/path_model.dart';
import 'path_theme.dart';

const double kNodeSize = 76;
const double kRowHeight = 104;

/// Botó circular 3D reutilitzable (lliçons i repàs).
class PathButton extends StatefulWidget {
  const PathButton({
    super.key,
    required this.child,
    required this.face,
    required this.side,
    required this.onTap,
    required this.isCurrent,
    required this.highlight,
    required this.reduce,
    this.pillLabel = 'COMENÇA',
    this.size = kNodeSize,
    this.semanticLabel,
  });

  final Widget child;
  final Gradient face;
  final Color side;
  final VoidCallback onTap;
  final bool isCurrent;
  final bool highlight;
  final bool reduce;
  final String pillLabel;
  final double size;
  final String? semanticLabel;

  @override
  State<PathButton> createState() => _PathButtonState();
}

class _PathButtonState extends State<PathButton> with TickerProviderStateMixin {
  AnimationController? _pulse;
  AnimationController? _glow;
  bool _pressed = false;

  AnimationController _makePulse() =>
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  AnimationController _makeGlow() =>
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void initState() {
    super.initState();
    if (widget.isCurrent && !widget.reduce) _pulse = _makePulse()..repeat(reverse: true);
    if (widget.highlight && !widget.reduce) _glow = _makeGlow()..forward();
  }

  @override
  void didUpdateWidget(PathButton old) {
    super.didUpdateWidget(old);
    if (widget.isCurrent && !old.isCurrent && !widget.reduce) {
      _pulse ??= _makePulse();
      _pulse!.repeat(reverse: true);
    } else if ((!widget.isCurrent || widget.reduce) && (_pulse?.isAnimating ?? false)) {
      _pulse!.stop();
      _pulse!.value = 0;
    }
    if (widget.highlight && !old.highlight && !widget.reduce) {
      _glow ??= _makeGlow();
      _glow!.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulse?.dispose();
    _glow?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final face = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: widget.face,
        boxShadow: [
          BoxShadow(color: widget.side, offset: Offset(0, _pressed ? 2 : 6)),
        ],
      ),
      child: Center(child: widget.child),
    );

    Widget node = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
      child: face,
    );

    final pulse = _pulse;
    if (widget.isCurrent && pulse != null) {
      node = AnimatedBuilder(
        animation: pulse,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(pulse.value);
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: size + 14 + t * 12,
                height: size + 14 + t * 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: widget.side.withValues(alpha: 0.35 * (1 - t)), width: 3),
                ),
              ),
              Transform.scale(scale: 1 + t * 0.05, child: child),
            ],
          );
        },
        child: node,
      );
    }

    final glow = _glow;
    if (widget.highlight && glow != null) {
      node = AnimatedBuilder(
        animation: glow,
        builder: (context, child) {
          final t = glow.value;
          final g = t < 0.5 ? t * 2 : (1 - t) * 2;
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: size + 34,
                height: size + 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.side.withValues(alpha: 0.28 * g),
                ),
              ),
              Transform.scale(scale: 1 + 0.16 * (1 - Curves.elasticOut.transform(t)), child: child),
            ],
          );
        },
        child: node,
      );
    }

    return SizedBox(
      width: size + 28,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (widget.isCurrent)
            Positioned(top: -30, child: _BeginPill(color: widget.side, label: widget.pillLabel)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) {
              setState(() => _pressed = false);
              widget.onTap();
            },
            onTapCancel: () => setState(() => _pressed = false),
            child: Semantics(
              button: true,
              label: widget.semanticLabel,
              child: Padding(padding: const EdgeInsets.all(10), child: node),
            ),
          ),
        ],
      ),
    );
  }
}

class _BeginPill extends StatelessWidget {
  const _BeginPill({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Text(label,
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
    ).animate().moveY(begin: 4, end: 0, duration: 400.ms, curve: Curves.easeOut);
  }
}

/// Node d'una lliçó.
class LessonNodeView extends StatelessWidget {
  const LessonNodeView({
    super.key,
    required this.node,
    required this.palette,
    required this.isCurrent,
    required this.highlight,
    required this.reduce,
    required this.onTap,
  });

  final LessonNode node;
  final IslandPalette palette;
  final bool isCurrent;
  final bool highlight;
  final bool reduce;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final locked = node.isLocked;
    // Acabada però no superada: color àmbar (no està al 100%).
    final partial = node.isCompleted && !node.passed;
    final accent = partial ? const Color(0xFFE0A32E) : palette.accent;
    final accentDark = partial ? const Color(0xFFA9761B) : palette.accentDark;

    final face = locked
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.surfaceContainerHighest, Color.lerp(scheme.surfaceContainerHighest, Colors.black, 0.08)!],
          )
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [accent, accentDark],
          );
    final side = locked
        ? Color.lerp(scheme.surfaceContainerHighest, Colors.black, 0.22)!
        : Color.lerp(accentDark, Colors.black, 0.25)!;
    final fg = locked ? scheme.onSurfaceVariant : Colors.white;

    final Widget icon = locked
        ? Icon(Icons.lock_rounded, color: fg, size: 30)
        : node.isCompleted
            ? Icon(Icons.check_rounded, color: fg, size: 40)
            : Text('${node.indexInUnit + 1}',
                style: TextStyle(color: fg, fontSize: 30, fontWeight: FontWeight.w800));

    return PathButton(
      face: face,
      side: side,
      onTap: onTap,
      isCurrent: isCurrent,
      highlight: highlight,
      reduce: reduce,
      semanticLabel: locked
          ? 'Classe ${node.indexInUnit + 1} (bloquejada)'
          : 'Classe ${node.indexInUnit + 1}${node.isCompleted ? ', completada' : ''}',
      child: icon,
    );
  }
}

/// Node del repàs de fi de tema.
class ReviewNodeView extends StatelessWidget {
  const ReviewNodeView({
    super.key,
    required this.review,
    required this.palette,
    required this.isCurrent,
    required this.highlight,
    required this.reduce,
    required this.onTap,
  });

  final ReviewNode review;
  final IslandPalette palette;
  final bool isCurrent;
  final bool highlight;
  final bool reduce;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final locked = review.isLocked;
    final face = locked
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.surfaceContainerHighest, Color.lerp(scheme.surfaceContainerHighest, Colors.black, 0.08)!],
          )
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.accent, palette.accentDark],
          );
    final side = locked
        ? Color.lerp(scheme.surfaceContainerHighest, Colors.black, 0.22)!
        : Color.lerp(palette.accentDark, Colors.black, 0.25)!;
    final fg = locked ? scheme.onSurfaceVariant : Colors.white;

    final Widget icon = locked
        ? Icon(Icons.lock_rounded, color: fg, size: 30)
        : review.isCompleted
            ? Icon(Icons.check_rounded, color: fg, size: 40)
            : Icon(Icons.menu_book_rounded, color: fg, size: 34);

    return PathButton(
      face: face,
      side: side,
      onTap: onTap,
      isCurrent: isCurrent,
      highlight: highlight,
      reduce: reduce,
      pillLabel: 'REPÀS',
      semanticLabel: locked ? 'Repàs de tema (bloquejat)' : 'Repàs de tema',
      child: icon,
    );
  }
}