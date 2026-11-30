// Tema visual del camí: paletes per tema, matemàtica del zigzag i el painter del
// camí continu (dues capes: base grisa i color que es va pintant fins al node
// actual). Tot dibuixat en codi, sense recursos de tercers (docs/PLAN.md §6).

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Paleta d'un tema. Només cal l'accent; el fons es deriva del tema.
class IslandPalette {
  const IslandPalette(this.accent, this.accentDark);
  final Color accent;
  final Color accentDark;
}

const List<IslandPalette> _palettes = [
  IslandPalette(Color(0xFF3BA55D), Color(0xFF2C7E47)), // verd
  IslandPalette(Color(0xFF2D9CDB), Color(0xFF1F6F9E)), // blau
  IslandPalette(Color(0xFFE0A32E), Color(0xFFA9761B)), // ambre
  IslandPalette(Color(0xFF8E6FD1), Color(0xFF654B9E)), // violeta
  IslandPalette(Color(0xFFE06C9A), Color(0xFFA84A70)), // rosa
  IslandPalette(Color(0xFF1FA89A), Color(0xFF147368)), // teal
];

IslandPalette paletteFor(int index) => _palettes[index % _palettes.length];

/// Amplitud del zigzag en funció de l'amplada disponible.
double pathAmplitude(double width) => (width * 0.28).clamp(42.0, 110.0);

/// Desplaçament horitzontal del node `index` respecte del centre (sinus).
double pathDx(int index, double width) =>
    pathAmplitude(width) * math.sin(index * math.pi / 2);

/// Camí continu que passa pel centre de tots els nodes.
///
/// Dibuixa una capa base grisa per tot el recorregut i, a sobre, una capa de
/// color fins al node `frontier`. `fill` (0..1) permet animar el rebliment.
class ContinuousPathPainter extends CustomPainter {
  ContinuousPathPainter({
    required this.points,
    required this.frontier,
    required this.fill,
    required this.baseColor,
    required this.color,
    required this.strokeWidth,
  });

  final List<Offset> points;
  final int frontier;
  final double fill;
  final Color baseColor;
  final Color color;
  final double strokeWidth;

  Path _smooth(List<Offset> pts) {
    final p = Path();
    if (pts.isEmpty) return p;
    p.moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      final midY = (a.dy + b.dy) / 2;
      p.cubicTo(a.dx, midY, b.dx, midY, b.dx, b.dy);
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = baseColor;

    if (points.length == 1) {
      canvas.drawCircle(points.first, strokeWidth / 2, base);
    } else {
      canvas.drawPath(_smooth(points), base);
    }

    if (frontier < 0) return;
    final upto = frontier.clamp(0, points.length - 1);
    final full = _smooth(points.sublist(0, upto + 1));
    final metrics = full.computeMetrics();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final lFull = metric.length;

    // Longitud del tram fins al node anterior (per animar només el segment nou).
    double lPrev = 0;
    if (upto > 0) {
      final prev = _smooth(points.sublist(0, upto));
      final pm = prev.computeMetrics();
      if (pm.isNotEmpty) lPrev = pm.first.length;
    }

    final f = fill.clamp(0.0, 1.0);
    final drawLen = lPrev + (lFull - lPrev) * f;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas.drawPath(metric.extractPath(0, drawLen), paint);
  }

  @override
  bool shouldRepaint(ContinuousPathPainter old) =>
      old.frontier != frontier ||
      old.fill != fill ||
      old.points.length != points.length ||
      old.color != color ||
      old.baseColor != baseColor ||
      old.strokeWidth != strokeWidth ||
      !_samePoints(old.points, points);

  bool _samePoints(List<Offset> a, List<Offset> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}