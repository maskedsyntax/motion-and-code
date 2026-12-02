import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const DeleteButtonApp());

class DeleteButtonApp extends StatelessWidget {
  const DeleteButtonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0707),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const DeleteButtonDemo(),
    );
  }
}

class DeleteButtonDemo extends StatefulWidget {
  const DeleteButtonDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<DeleteButtonDemo> createState() => _DeleteButtonDemoState();
}

// Timeline beats, in seconds of the eight-second loop.
const _loop = 8.0;
const _pressT = 0.9; // the button is tapped
const _morphT = 1.0; // pill becomes a trash can
const _openT = 1.55; // lid flips open
const _fallT = 2.0; // the file arcs in and crumples
const _closeT = 2.85; // lid slams
const _shudderT = 3.05; // can shudders, dust puffs
const _unmorphT = 3.7; // can folds back into the button
const _deletedT = 4.2; // "Deleted" rests, Undo offered
const _undoT = 5.7; // Undo is tapped
const _restoreT = 5.85; // the file pops back

double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0, 1);
double _bump(double t, double a, double b) => math.sin(_seg(t, a, b) * math.pi);

class _DeleteButtonDemoState extends State<DeleteButtonDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cycle =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 8000),
        )
        ..addListener(() => setState(() {}))
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed && _cycle.value == 1) {
            if (widget.autoPlay) {
              _cycle.repeat();
            } else {
              _cycle.value = 0;
            }
          }
        });

  double get _t => _cycle.value * _loop;
  bool get _isIdle => _t < _pressT || _t >= _restoreT + 0.7;
  bool get _isDeleted => _t >= _deletedT && _t < _undoT;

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

  void _delete() {
    if (!_isIdle) return;
    _cycle.value = _pressT / _loop;
    if (widget.autoPlay) {
      _cycle.forward();
    } else {
      _cycle.animateTo((_undoT - 0.2) / _loop);
    }
  }

  void _undo() {
    if (_t < _deletedT - 0.3 || _t >= _undoT) return;
    _cycle.value = _undoT / _loop;
    _cycle.forward();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final t = _t;
    final status = t < _pressT
        ? 'TAP TO DELETE'
        : t < _shudderT
        ? 'DELETING'
        : t < _undoT
        ? '1 ITEM MOVED TO TRASH'
        : t < _restoreT + 0.9
        ? 'RESTORED'
        : 'TAP TO DELETE';
    final undoOpacity = (_seg(t, 3.4, 3.7) - _seg(t, _undoT + 0.05, 6.0)).clamp(
      0.0,
      1.0,
    );
    final undoScale = 1 - 0.08 * _bump(t, _undoT - 0.15, _undoT + 0.05);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, 0.25),
                radius: 1.1,
                colors: [Color(0xFF2E0F0D), Color(0xFF0A0505)],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 44, 24, 32),
              child: Column(
                children: [
                  const Text(
                    'MOTION / 023',
                    style: TextStyle(
                      color: Color(0xFFFF6B5E),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.8,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'LET IT\nGO.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      height: 0.88,
                      fontSize: 46,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.6,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Gone for good. Until you undo.',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final geometry = _Geometry(constraints.biggest);
                        return Stack(
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                key: const Key('delete-scene'),
                                painter: _DeletePainter(
                                  t: t,
                                  reduced: reduced,
                                  geometry: geometry,
                                ),
                              ),
                            ),
                            Positioned.fromRect(
                              rect: geometry.pill,
                              child: Semantics(
                                button: true,
                                enabled: _isIdle,
                                label: 'Delete final_FINAL_v7.fig',
                                child: GestureDetector(
                                  key: const Key('delete-button'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _delete,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    height: 40,
                    child: Opacity(
                      opacity: undoOpacity,
                      child: Transform.scale(
                        scale: undoScale,
                        child: Semantics(
                          button: true,
                          enabled: _isDeleted,
                          label: 'Undo delete',
                          child: GestureDetector(
                            key: const Key('delete-undo'),
                            onTap: undoOpacity > 0 ? _undo : null,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.undo_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'UNDO',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    status,
                    key: const Key('delete-status'),
                    style: TextStyle(
                      color: status == 'TAP TO DELETE'
                          ? Colors.white38
                          : status == 'RESTORED'
                          ? const Color(0xFF8DF0B4)
                          : const Color(0xFFFF6B5E),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3.1,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'TAP  ·  DROP  ·  UNDO',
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
      ),
    );
  }
}

/// Shared layout for the painter and the hit-test overlay.
class _Geometry {
  _Geometry(this.size)
    : card = Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.27),
        width: math.min(size.width - 24, 300),
        height: 88,
      ),
      pill = Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.82),
        width: math.min(size.width - 40, 250),
        height: 68,
      ),
      can = Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.71),
        width: 120,
        height: 138,
      );

  final Size size;
  final Rect card;
  final Rect pill;
  final Rect can;
}

class _DeletePainter extends CustomPainter {
  const _DeletePainter({
    required this.t,
    required this.reduced,
    required this.geometry,
  });

  final double t;
  final bool reduced;
  final _Geometry geometry;

  static const _red = Color(0xFFFF5A4E);
  static const _redDeep = Color(0xFFC92E25);

  @override
  void paint(Canvas canvas, Size size) {
    final morph = reduced
        ? 0.0
        : Curves.easeInOutCubic.transform(_seg(t, _morphT, _openT)) -
              Curves.easeInOutCubic.transform(_seg(t, _unmorphT, _deletedT));

    // Shudder after the lid slams.
    final s = _seg(t, _shudderT, _shudderT + 0.6);
    final shake = reduced || s == 0 || s == 1
        ? 0.0
        : math.sin(s * math.pi * 7) * (1 - s);

    canvas.save();
    canvas.translate(shake * 7, 0);
    final pivot = geometry.can.bottomCenter;
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(shake * 0.05);
    canvas.translate(-pivot.dx, -pivot.dy);
    if (morph > 0.4) _paintLid(canvas, morph);
    canvas.restore();

    _paintCard(canvas);

    canvas.save();
    canvas.translate(shake * 7, 0);
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(shake * 0.05);
    final slam = reduced ? 0.0 : _bump(t, _shudderT - 0.05, _shudderT + 0.2);
    canvas.scale(1 + slam * 0.04, 1 - slam * 0.06);
    canvas.translate(-pivot.dx, -pivot.dy);
    _paintBody(canvas, morph);
    canvas.restore();

    if (!reduced) _paintDust(canvas);
  }

  void _paintBody(Canvas canvas, double morph) {
    final press = 1 - 0.06 * _bump(t, _pressT, _pressT + 0.25);
    final undoPress = 1 - 0.04 * _bump(t, _undoT - 0.15, _undoT + 0.05);
    final pillRect = Rect.fromCenter(
      center: geometry.pill.center,
      width: geometry.pill.width * press,
      height: geometry.pill.height * press * undoPress,
    );
    final pill = RRect.fromRectAndRadius(
      pillRect,
      Radius.circular(pillRect.height / 2),
    );
    final can = RRect.fromRectAndCorners(
      geometry.can,
      topLeft: const Radius.circular(8),
      topRight: const Radius.circular(8),
      bottomLeft: const Radius.circular(24),
      bottomRight: const Radius.circular(24),
    );
    final shape = RRect.lerp(pill, can, morph)!;

    final deleted =
        _seg(t, _deletedT - 0.25, _deletedT) -
        _seg(t, _restoreT, _restoreT + 0.3);
    final fill = Color.lerp(_red, const Color(0xFF2B2222), deleted)!;
    final fillDeep = Color.lerp(_redDeep, const Color(0xFF201919), deleted)!;

    canvas.drawShadow(
      Path()..addRRect(shape),
      fill.withValues(alpha: 0.55),
      18 + morph * 10,
      false,
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [fill, fillDeep],
        ).createShader(shape.outerRect),
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.22),
    );

    // Can ribs.
    final ribs = _seg(morph, 0.6, 1);
    if (ribs > 0) {
      final rib = Paint()
        ..color = const Color(0xFF6E1510).withValues(alpha: 0.55 * ribs)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      final r = shape.outerRect;
      for (final dx in [-28.0, 0.0, 28.0]) {
        canvas.drawLine(
          Offset(r.center.dx + dx, r.top + 30),
          Offset(r.center.dx + dx, r.bottom - 26),
          rib,
        );
      }
    }

    // Label: a small trash icon + "Delete", or a check + "Deleted".
    final labelAlpha = (1 - morph * 3).clamp(0.0, 1.0);
    if (labelAlpha == 0) return;
    final isDeleted = t >= _shudderT && t < _restoreT;
    final text = TextPainter(
      text: TextSpan(
        text: isDeleted ? 'Deleted' : 'Delete',
        style: TextStyle(
          color: Colors.white.withValues(alpha: labelAlpha),
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final iconSize = 22.0;
    final total = iconSize + 10 + text.width;
    final left = shape.center.dx - total / 2;
    final iconCenter = Offset(left + iconSize / 2, shape.center.dy);
    if (isDeleted) {
      final check = Path()
        ..moveTo(iconCenter.dx - 8, iconCenter.dy)
        ..lineTo(iconCenter.dx - 2, iconCenter.dy + 6)
        ..lineTo(iconCenter.dx + 9, iconCenter.dy - 7);
      canvas.drawPath(
        check,
        Paint()
          ..color = const Color(0xFF8DF0B4).withValues(alpha: labelAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    } else {
      _paintTrashIcon(canvas, iconCenter, labelAlpha);
    }
    text.paint(
      canvas,
      Offset(left + iconSize + 10, shape.center.dy - text.height / 2),
    );
  }

  void _paintTrashIcon(Canvas canvas, Offset c, double alpha) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final body = Path()
      ..moveTo(c.dx - 7, c.dy - 4)
      ..lineTo(c.dx - 5.5, c.dy + 9)
      ..lineTo(c.dx + 5.5, c.dy + 9)
      ..lineTo(c.dx + 7, c.dy - 4);
    canvas.drawPath(body, paint);
    canvas.drawLine(
      Offset(c.dx - 10, c.dy - 7),
      Offset(c.dx + 10, c.dy - 7),
      paint,
    );
    canvas.drawLine(
      Offset(c.dx - 3, c.dy - 10),
      Offset(c.dx + 3, c.dy - 10),
      paint,
    );
  }

  void _paintLid(Canvas canvas, double morph) {
    final alpha = _seg(morph, 0.75, 0.95);
    final open = Curves.easeOutBack.transform(_seg(t, _openT, _fallT));
    final close = Curves.easeInCubic.transform(_seg(t, _closeT, _shudderT));
    final rebound = 0.14 * _bump(t, _shudderT, _shudderT + 0.22);
    // Positive is clockwise on screen: the free end swings up and over the hinge.
    final angle = 1.75 * open * (1 - close) + rebound;

    final can = geometry.can;
    final lid = Rect.fromLTRB(
      can.left - 9,
      can.top - 18,
      can.right + 9,
      can.top - 3,
    );
    final hinge = lid.bottomRight;
    canvas.save();
    canvas.translate(hinge.dx, hinge.dy);
    canvas.rotate(angle);
    canvas.translate(-hinge.dx, -hinge.dy);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _red.withValues(alpha: alpha),
          _redDeep.withValues(alpha: alpha),
        ],
      ).createShader(lid);
    canvas.drawRRect(
      RRect.fromRectAndRadius(lid, const Radius.circular(6)),
      paint,
    );
    final handle = Rect.fromCenter(
      center: Offset(lid.center.dx, lid.top - 5),
      width: 42,
      height: 12,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        handle,
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      ),
      Paint()..color = _redDeep.withValues(alpha: alpha),
    );
    canvas.restore();
  }

  void _paintCard(Canvas canvas) {
    final card = geometry.card;
    double opacity;
    double scale = 1;
    double angle = 0;
    double crumple = 0;
    var center = card.center;

    if (reduced) {
      opacity =
          1 - _seg(t, _morphT, _openT) + _seg(t, _restoreT, _restoreT + 0.5);
      opacity = opacity.clamp(0, 1);
    } else if (t >= _closeT && t < _restoreT) {
      return;
    } else if (t >= _fallT && t < _closeT) {
      final p = Curves.easeInOutCubic.transform(
        _seg(t, _fallT, _closeT - 0.05),
      );
      final start = card.center;
      final end = Offset(geometry.can.center.dx, geometry.can.top + 30);
      final control = Offset(
        start.dx - geometry.size.width * 0.32,
        start.dy - geometry.size.height * 0.1,
      );
      center = Offset(
        _quad(start.dx, control.dx, end.dx, p),
        _quad(start.dy, control.dy, end.dy, p),
      );
      scale = 1 - 0.68 * p;
      angle = -1.1 * p;
      crumple = Curves.easeOutCubic.transform(_seg(t, _fallT, _fallT + 0.55));
      opacity = 1;
    } else if (t >= _restoreT) {
      final pop = _seg(t, _restoreT, _restoreT + 0.55);
      scale = Curves.easeOutBack.transform(pop);
      opacity = _seg(t, _restoreT, _restoreT + 0.2);
      center =
          card.center + Offset(0, 18 * (1 - Curves.easeOut.transform(pop)));
    } else {
      opacity = 1;
      // A nervous little hover before the tap.
      center = card.center.translate(0, math.sin(t * 2.6) * 2.5);
    }
    if (opacity <= 0 || scale <= 0) return;

    canvas.save();
    // The paper disappears below the can's rim.
    if (!reduced && t >= _fallT) {
      canvas.clipRect(Rect.fromLTRB(-1e4, -1e4, 1e4, geometry.can.top - 2));
    }
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.scale(scale);
    final local = Rect.fromCenter(
      center: Offset.zero,
      width: card.width,
      height: card.height,
    );

    final fill = Color.lerp(
      const Color(0xFF231C1C),
      const Color(0xFFEDE6DA),
      crumple,
    )!.withValues(alpha: opacity);
    final path = crumple == 0
        ? (Path()..addRRect(
            RRect.fromRectAndRadius(local, const Radius.circular(20)),
          ))
        : _crumpled(local, crumple);
    canvas.drawShadow(path, Colors.black, 14, false);
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.14 * opacity),
    );
    if (crumple > 0.15) _paintCreases(canvas, local, crumple);

    final contentAlpha = (opacity * (1 - crumple * 2.5)).clamp(0.0, 1.0);
    if (contentAlpha > 0) _paintCardContent(canvas, local, contentAlpha);
    canvas.restore();
  }

  void _paintCardContent(Canvas canvas, Rect r, double alpha) {
    final tile = Rect.fromLTWH(r.left + 18, r.center.dy - 26, 52, 52);
    canvas.drawRRect(
      RRect.fromRectAndRadius(tile, const Radius.circular(14)),
      Paint()..color = const Color(0xFFFF6B5E).withValues(alpha: 0.16 * alpha),
    );
    // A dog-eared document glyph.
    final doc = Path()
      ..moveTo(tile.center.dx - 10, tile.center.dy - 14)
      ..lineTo(tile.center.dx + 4, tile.center.dy - 14)
      ..lineTo(tile.center.dx + 11, tile.center.dy - 7)
      ..lineTo(tile.center.dx + 11, tile.center.dy + 14)
      ..lineTo(tile.center.dx - 10, tile.center.dy + 14)
      ..close();
    canvas.drawPath(
      doc,
      Paint()
        ..color = const Color(0xFFFF8A7F).withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );

    final name = TextPainter(
      text: TextSpan(
        text: 'final_FINAL_v7.fig',
        style: TextStyle(
          color: Colors.white.withValues(alpha: alpha),
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 110);
    final meta = TextPainter(
      text: TextSpan(
        text: '4.2 MB  ·  Edited 2 years ago',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.42 * alpha),
          fontSize: 11.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 110);
    final x = tile.right + 16;
    name.paint(canvas, Offset(x, r.center.dy - name.height - 1));
    meta.paint(canvas, Offset(x, r.center.dy + 3));
  }

  /// The card's outline pulled toward a jagged paper ball.
  Path _crumpled(Rect r, double c) {
    final radius = r.shortestSide * 0.62;
    final path = Path();
    const count = 28;
    for (var i = 0; i < count; i++) {
      final p = _perimeter(r, i / count);
      final dir = p.direction;
      final jag = 1 + (_noise(i) - 0.5) * 0.42 * c;
      final ball = Offset.fromDirection(dir, radius * jag);
      final q = Offset.lerp(p, ball, Curves.easeOut.transform(c))!;
      if (i == 0) {
        path.moveTo(q.dx, q.dy);
      } else {
        path.lineTo(q.dx, q.dy);
      }
    }
    return path..close();
  }

  void _paintCreases(Canvas canvas, Rect r, double c) {
    final radius = r.shortestSide * 0.62 * c + r.width / 2 * (1 - c);
    final paint = Paint()
      ..color = const Color(0xFF8C8172).withValues(alpha: 0.7 * c)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 6; i++) {
      final a = _noise(i + 40) * math.pi * 2;
      final b = a + 1.6 + _noise(i + 80) * 1.8;
      canvas.drawLine(
        Offset.fromDirection(a, radius * 0.75),
        Offset.fromDirection(b, radius * 0.5),
        paint,
      );
    }
  }

  void _paintDust(Canvas canvas) {
    final d = _seg(t, _shudderT - 0.05, _shudderT + 0.6);
    if (d == 0 || d == 1) return;
    final travel = Curves.easeOutCubic.transform(d);
    final fade = 1 - d;
    final rim = geometry.can.top - 6;
    for (var i = 0; i < 12; i++) {
      final side = i.isEven ? -1.0 : 1.0;
      final origin = Offset(
        geometry.can.center.dx + side * (geometry.can.width / 2 + 4),
        rim,
      );
      final angle = side < 0
          ? math.pi + 0.2 + _noise(i) * 0.9
          : -0.2 - _noise(i) * 0.9;
      final dist = travel * (26 + _noise(i + 7) * 34);
      canvas.drawCircle(
        origin + Offset.fromDirection(angle, dist),
        2 + _noise(i + 3) * 2.5,
        Paint()..color = const Color(0xFFE8D9CF).withValues(alpha: 0.6 * fade),
      );
    }
  }

  static double _quad(double a, double b, double c, double p) =>
      (1 - p) * (1 - p) * a + 2 * (1 - p) * p * b + p * p * c;

  static double _noise(int i) {
    final x = math.sin(i * 12.9898 + 4.1) * 43758.5453;
    return x - x.floorToDouble();
  }

  static Offset _perimeter(Rect r, double u) {
    final w = r.width, h = r.height, total = 2 * (w + h);
    var d = u * total;
    if (d < w) return Offset(r.left + d, r.top);
    d -= w;
    if (d < h) return Offset(r.right, r.top + d);
    d -= h;
    if (d < w) return Offset(r.right - d, r.bottom);
    d -= w;
    return Offset(r.left, r.bottom - d);
  }

  @override
  bool shouldRepaint(covariant _DeletePainter oldDelegate) =>
      t != oldDelegate.t ||
      reduced != oldDelegate.reduced ||
      geometry.size != oldDelegate.geometry.size;
}
