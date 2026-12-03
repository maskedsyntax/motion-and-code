import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

void main() => runApp(const LiquidBlobLoaderApp());

class LiquidBlobLoaderApp extends StatelessWidget {
  const LiquidBlobLoaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF120805),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const LiquidBlobLoaderDemo(),
    );
  }
}

const blobLoopSeconds = 8.0;
const blobLoadStartT = 0.4;
const blobLoadEndT = 6.0;
const blobMergeT = 6.6;
const blobDoneT = 6.75;
const blobResetT = 7.5;
const blobSatellites = 5;

const _accent = Color(0xFFFF9A4C);

@immutable
class Blob {
  const Blob(this.center, this.radius);

  final Offset center;
  final double radius;
}

double _seg(double t, double start, double end) =>
    ((t - start) / (end - start)).clamp(0.0, 1.0);

double blobSpreadAt(double t) {
  final out = Curves.easeOutCubic.transform(_seg(t, 0, 0.9));
  final back = Curves.easeInCubic.transform(_seg(t, 5.7, blobMergeT));
  return out * (1 - back);
}

List<Blob> blobFieldAt(double t, {bool still = false}) {
  final spread = still ? 0.0 : blobSpreadAt(t);
  final grow =
      Curves.easeOutBack.transform(_seg(t, 5.9, blobDoneT)) *
      (1 - Curves.easeInOutCubic.transform(_seg(t, blobResetT, 7.95)));
  final pulse = still ? 0.0 : math.sin(t * math.pi) * 3 * spread;
  final blobs = [Blob(Offset.zero, 46 + pulse + 12 * grow)];
  for (var i = 0; i < blobSatellites; i++) {
    final wave =
        0.5 - 0.5 * math.cos(2 * math.pi * (t / 2 + i / blobSatellites));
    final angle =
        2 * math.pi * i / blobSatellites + t * 2 * math.pi / blobLoopSeconds;
    final distance = spread * (36 + 72 * wave);
    blobs.add(Blob(Offset.fromDirection(angle, distance), 20 + 6 * wave));
    blobs.add(
      Blob(
        Offset.fromDirection(angle - 0.32, distance * 1.18),
        (11 + 5 * wave) * spread,
      ),
    );
  }
  return blobs;
}

double blobProgressAt(double t) {
  if (t >= blobResetT) {
    return 1 - Curves.easeInOutCubic.transform(_seg(t, blobResetT, 7.95));
  }
  final p = _seg(t, blobLoadStartT, blobLoadEndT);
  const steps = 3 * 2 * math.pi;
  return (p - math.sin(p * steps) / steps).clamp(0.0, 1.0);
}

double blobCheckAt(double t) =>
    Curves.easeOutCubic.transform(_seg(t, blobDoneT, blobDoneT + 0.4)) *
    (1 - _seg(t, blobResetT, blobResetT + 0.25));

double blobSquashAt(double t) {
  final age = t - blobMergeT;
  if (age < 0 || age > 1.4) return 0;
  return 0.16 * math.sin(age * 14) * math.exp(-age * 4);
}

String blobStatusAt(double t) {
  if (t < blobLoadStartT) return 'WARMING UP';
  if (t < blobLoadEndT) {
    final p = blobProgressAt(t);
    if (p < 0.34) return 'SPLITTING';
    if (p < 0.67) return 'MERGING';
    return 'ALMOST LIQUID';
  }
  if (t < blobDoneT) return 'POURING';
  if (t < blobResetT) return 'READY';
  return 'AGAIN';
}

class LiquidBlobLoaderDemo extends StatefulWidget {
  const LiquidBlobLoaderDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<LiquidBlobLoaderDemo> createState() => _LiquidBlobLoaderDemoState();
}

class _LiquidBlobLoaderDemoState extends State<LiquidBlobLoaderDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cycle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 8000),
  );

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay) _cycle.repeat();
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  void _restart() {
    if (widget.autoPlay) {
      _cycle
        ..value = 0
        ..repeat();
    } else {
      _cycle.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Scaffold(
      body: AnimatedBuilder(
        animation: _cycle,
        builder: (context, _) {
          final t = _cycle.value * blobLoopSeconds;
          final progress = blobProgressAt(t);
          final status = blobStatusAt(t);
          final percent = (progress * 100).round();
          return Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, 0.1),
                    radius: 1.05,
                    colors: [Color(0xFF34150A), Color(0xFF0C0503)],
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 44, 24, 32),
                  child: Column(
                    children: [
                      const Text(
                        'MOTION / 026',
                        style: TextStyle(
                          color: _accent,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.8,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'MELTING.\nPLEASE WAIT.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          height: 0.88,
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -2.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Eleven circles. One field. Zero shaders.',
                        style: TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                      const Spacer(),
                      Semantics(
                        label: 'Liquid blob loader',
                        value: '$percent percent',
                        child: GestureDetector(
                          key: const Key('blob-loader'),
                          behavior: HitTestBehavior.opaque,
                          onTap: _restart,
                          child: CustomPaint(
                            key: const Key('blob-scene'),
                            size: const Size(330, 330),
                            painter: _BlobPainter(
                              blobs: blobFieldAt(t, still: reduced),
                              progress: progress,
                              check: blobCheckAt(t),
                              squash: reduced ? 0 : blobSquashAt(t),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        status,
                        key: const Key('blob-status'),
                        style: TextStyle(
                          color: status == 'READY' ? _accent : Colors.white38,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 3.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$percent%',
                        key: const Key('blob-percent'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'FIELD  ·  CONTOUR  ·  GOO',
                        style: TextStyle(
                          color: Colors.white30,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

const _cell = 4.0;

const _reach = 1.35;
const _iso = (1 - 1 / (_reach * _reach)) * (1 - 1 / (_reach * _reach));

double _fieldAt(Offset p, List<Blob> blobs) {
  var sum = 0.0;
  for (final blob in blobs) {
    final d = p - blob.center;
    final r = blob.radius * _reach;
    final falloff = 1 - (d.dx * d.dx + d.dy * d.dy) / (r * r);
    if (falloff > 0) sum += falloff * falloff;
  }
  return sum;
}

Path blobContour(List<Blob> blobs, Rect area) {
  final cols = (area.width / _cell).ceil() + 1;
  final rows = (area.height / _cell).ceil() + 1;
  final field = Float64List(cols * rows);
  for (var y = 0; y < rows; y++) {
    for (var x = 0; x < cols; x++) {
      final p = area.topLeft + Offset(x * _cell, y * _cell);
      field[y * cols + x] = _fieldAt(p, blobs);
    }
  }

  Offset corner(int x, int y) => area.topLeft + Offset(x * _cell, y * _cell);

  Offset crossing(int id) {
    final i = id >> 1;
    final x = i % cols;
    final y = i ~/ cols;
    final x2 = id.isEven ? x + 1 : x;
    final y2 = id.isEven ? y : y + 1;
    final a = field[i];
    final b = field[y2 * cols + x2];
    final k = ((_iso - a) / (b - a)).clamp(0.0, 1.0);
    return Offset.lerp(corner(x, y), corner(x2, y2), k)!;
  }

  final links = <int, List<int>>{};
  void link(int a, int b) {
    links.putIfAbsent(a, () => []).add(b);
    links.putIfAbsent(b, () => []).add(a);
  }

  for (var y = 0; y < rows - 1; y++) {
    for (var x = 0; x < cols - 1; x++) {
      final i = y * cols + x;
      final top = i * 2;
      final left = i * 2 + 1;
      final bottom = (i + cols) * 2;
      final right = (i + 1) * 2 + 1;
      final mask =
          (field[i] >= _iso ? 1 : 0) |
          (field[i + 1] >= _iso ? 2 : 0) |
          (field[i + cols + 1] >= _iso ? 4 : 0) |
          (field[i + cols] >= _iso ? 8 : 0);
      bool centerIn() =>
          _fieldAt(corner(x, y) + const Offset(_cell / 2, _cell / 2), blobs) >=
          _iso;
      switch (mask) {
        case 1 || 14:
          link(left, top);
        case 2 || 13:
          link(top, right);
        case 3 || 12:
          link(left, right);
        case 4 || 11:
          link(right, bottom);
        case 6 || 9:
          link(top, bottom);
        case 7 || 8:
          link(left, bottom);
        case 5 when centerIn():
          link(top, right);
          link(bottom, left);
        case 5:
          link(left, top);
          link(right, bottom);
        case 10 when centerIn():
          link(left, top);
          link(right, bottom);
        case 10:
          link(top, right);
          link(bottom, left);
      }
    }
  }

  final path = Path()..fillType = PathFillType.evenOdd;
  final seen = <int>{};
  for (final start in links.keys) {
    if (seen.contains(start)) continue;
    var previous = -1;
    var current = start;
    final first = crossing(start);
    path.moveTo(first.dx, first.dy);
    while (seen.add(current)) {
      final p = crossing(current);
      path.lineTo(p.dx, p.dy);
      final next = links[current]!.firstWhere(
        (n) => n != previous,
        orElse: () => links[current]!.first,
      );
      previous = current;
      current = next;
    }
    path.close();
  }
  return path;
}

class _BlobPainter extends CustomPainter {
  const _BlobPainter({
    required this.blobs,
    required this.progress,
    required this.check,
    required this.squash,
  });

  final List<Blob> blobs;
  final double progress;
  final double check;
  final double squash;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final heat = Rect.fromCircle(center: c, radius: 150);

    canvas.drawCircle(
      c,
      150,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _accent.withValues(alpha: 0.2),
            _accent.withValues(alpha: 0),
          ],
        ).createShader(heat),
    );

    final ring = Rect.fromCircle(center: c, radius: 152);
    canvas.drawCircle(
      c,
      152,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.07),
    );
    canvas.drawArc(
      ring,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = _accent,
    );

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(1 + squash, 1 - squash);

    final goo = blobContour(
      blobs,
      Rect.fromCircle(center: Offset.zero, radius: 146),
    );
    canvas.drawPath(
      goo,
      Paint()
        ..color = const Color(0xFFFF5A2E).withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawPath(
      goo,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.4),
          radius: 0.75,
          colors: [
            Color(0xFFFFE2A6),
            Color(0xFFFF8A3D),
            Color(0xFFE2333F),
            Color(0xFF6E0D33),
          ],
          stops: [0, 0.3, 0.68, 1],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 150)),
    );

    if (check > 0) {
      final tick = Path()
        ..moveTo(-19, 2)
        ..lineTo(-5, 16)
        ..lineTo(21, -12);
      final drawn = Path();
      for (final metric in tick.computeMetrics()) {
        drawn.addPath(
          metric.extractPath(0, metric.length * check),
          Offset.zero,
        );
      }
      canvas.drawPath(
        drawn,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFF3A0816),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BlobPainter oldDelegate) => true;
}
