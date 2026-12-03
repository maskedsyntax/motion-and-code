import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const NeonCoastApp());

class NeonCoastApp extends StatelessWidget {
  const NeonCoastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF12061F),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const NeonCoastDemo(),
    );
  }
}

const coastLoopSeconds = 10.0;
const coastLoadStartT = 0.3;
const coastLoadEndT = 9.0;
const coastCars = 12;

const _sunTop = Color(0xFFFFE36E);
const _sunBottom = Color(0xFFFF4F8B);
const _neon = Color(0xFFFF5FA2);

double _seg(double t, double start, double end) =>
    ((t - start) / (end - start)).clamp(0.0, 1.0);

int _hash(int a, int b) {
  var h = a * 374761393 + b * 668265263;
  h = (h ^ (h >> 13)) * 1274126177;
  return (h ^ (h >> 16)) & 0x7fffffff;
}

double coastProgressAt(double t) {
  if (t > coastLoadEndT + 0.3) {
    return 1 - Curves.easeInOutCubic.transform(_seg(t, 9.3, 9.9));
  }
  final p = _seg(t, coastLoadStartT, coastLoadEndT);
  const steps = 2 * 2 * math.pi;
  return (p - math.sin(p * steps) / steps).clamp(0.0, 1.0);
}

String coastStatusAt(double t) {
  if (t > coastLoadEndT + 0.3) return 'STARTING';
  if (t >= coastLoadEndT) return 'READY';
  return 'LOADING';
}

double coastCarAt(int car, double t) {
  final laps = 1 + _hash(car, 7) % 2;
  final phase = (_hash(car, 3) % 1000) / 1000;
  return (phase + laps * t / coastLoopSeconds) % 1;
}

double coastSwayAt(int palm, double t) =>
    0.045 * math.sin(2 * math.pi * (2 * t / coastLoopSeconds) + palm * 1.7);

class NeonCoastDemo extends StatefulWidget {
  const NeonCoastDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<NeonCoastDemo> createState() => _NeonCoastDemoState();
}

class _NeonCoastDemoState extends State<NeonCoastDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cycle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 10000),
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
      body: GestureDetector(
        key: const Key('coast-scene'),
        behavior: HitTestBehavior.opaque,
        onTap: _restart,
        child: AnimatedBuilder(
          animation: _cycle,
          builder: (context, _) {
            final t = _cycle.value * coastLoopSeconds;
            final scene = reduced ? 2.0 : t;
            final progress = coastProgressAt(t);
            final percent = (progress * 100).round();
            final status = coastStatusAt(t);
            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(painter: _CoastPainter(scene)),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(26, 40, 26, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MOTION / 030',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.8,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'NEON\nCOAST',
                          style: TextStyle(
                            fontSize: 74,
                            height: 0.86,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            letterSpacing: -3,
                            shadows: [
                              Shadow(color: _neon, blurRadius: 24),
                              Shadow(
                                color: Color(0x99000000),
                                offset: Offset(0, 4),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'EAST SHORE  ·  7:42 PM',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.4,
                          ),
                        ),
                        const Spacer(),
                        Semantics(
                          container: true,
                          label: 'Loading',
                          value: '$percent percent',
                          child: Row(
                            children: [
                              Text(
                                status,
                                key: const Key('coast-status'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 3,
                                ),
                              ),
                              const SizedBox(width: 10),
                              _Spinner(t: scene),
                              const Spacer(),
                              Text(
                                '$percent%',
                                key: const Key('coast-percent'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: SizedBox(
                            height: 4,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ColoredBox(
                                  color: Colors.white.withValues(alpha: 0.18),
                                ),
                                FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: progress,
                                  child: const DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      boxShadow: [
                                        BoxShadow(color: _neon, blurRadius: 8),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            width: 5,
            height: 5,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(
                alpha: 0.25 + 0.75 * (0.5 + 0.5 * math.sin(t * 6 - i * 0.9)),
              ),
            ),
          ),
      ],
    );
  }
}

class _CoastPainter extends CustomPainter {
  const _CoastPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizon = h * 0.6;

    _paintSky(canvas, size, horizon);
    _paintSun(canvas, w, horizon);
    _paintClouds(canvas, w, horizon);
    _paintSkyline(canvas, w, horizon);
    _paintWater(canvas, size, horizon);
    _paintBridge(canvas, w, horizon);
    _paintPalms(canvas, size);
  }

  void _paintSky(Canvas canvas, Size size, double horizon) {
    final sky = Rect.fromLTWH(0, 0, size.width, horizon);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF12061F),
            Color(0xFF3B0F5C),
            Color(0xFFB8327A),
            Color(0xFFFF8A4C),
          ],
          stops: [0, 0.38, 0.78, 1],
        ).createShader(sky),
    );
    final star = Paint()..color = Colors.white;
    for (var i = 0; i < 40; i++) {
      final x = (_hash(i, 1) % 1000) / 1000 * size.width;
      final y = (_hash(i, 2) % 1000) / 1000 * horizon * 0.45;
      final twinkle =
          0.5 + 0.5 * math.sin(2 * math.pi * t / coastLoopSeconds * 3 + i);
      star.color = Colors.white.withValues(alpha: 0.15 + 0.45 * twinkle);
      canvas.drawCircle(Offset(x, y), 0.6 + (i % 3) * 0.35, star);
    }
  }

  void _paintSun(Canvas canvas, double w, double horizon) {
    final radius = w * 0.34;
    final center = Offset(w * 0.5, horizon - radius * 0.62);
    final sun = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius * 1.3,
      Paint()
        ..color = _sunBottom.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40),
    );
    canvas.saveLayer(sun.inflate(2), Paint());
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_sunTop, Color(0xFFFF9A52), _sunBottom],
        ).createShader(sun),
    );
    final cut = Paint()..blendMode = BlendMode.dstOut;
    const bands = 7;
    final scroll = (t / coastLoopSeconds * 2) % 1;
    for (var i = 0; i < bands + 1; i++) {
      final k = (i + scroll) / bands;
      final y = center.dy - radius * 0.1 + k * radius * 0.85;
      final gap = 1.5 + 8 * k;
      canvas.drawRect(Rect.fromLTRB(sun.left, y, sun.right, y + gap), cut);
    }
    canvas.restore();
  }

  void _paintClouds(Canvas canvas, double w, double horizon) {
    final paint = Paint()
      ..color = const Color(0xFF5A1F6E).withValues(alpha: 0.55);
    for (var i = 0; i < 4; i++) {
      final span = w + 260;
      final x =
          ((_hash(i, 9) % 1000) / 1000 + t / coastLoopSeconds) % 1 * span - 130;
      final y = horizon * (0.42 + 0.12 * i);
      final length = 90.0 + _hash(i, 4) % 90;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: length, height: 7),
          const Radius.circular(4),
        ),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x + length * 0.2, y + 10),
            width: length * 0.6,
            height: 5,
          ),
          const Radius.circular(3),
        ),
        paint,
      );
    }
  }

  void _paintSkyline(Canvas canvas, double w, double horizon) {
    final far = Paint()..color = const Color(0xFF4A1A5E);
    var x = -10.0;
    for (var i = 0; x < w; i++) {
      final width = 22.0 + _hash(i, 11) % 26;
      final height = 30.0 + _hash(i, 12) % 70;
      canvas.drawRect(Rect.fromLTWH(x, horizon - height, width, height), far);
      x += width + 2;
    }

    final near = Paint()..color = const Color(0xFF1E0A2E);
    final window = Paint();
    final tick = (t * 1.5).floor();
    x = -6.0;
    for (var i = 0; x < w; i++) {
      final width = 30.0 + _hash(i, 21) % 34;
      final tall = _hash(i, 22) % 6 == 0;
      final height = (tall ? 120.0 : 40.0) + _hash(i, 23) % 60;
      final rect = Rect.fromLTWH(x, horizon - height, width, height);
      if (x < w * 0.22 || x > w * 0.74 || tall) {
        canvas.drawRect(rect, near);
        if (tall) {
          canvas.drawRect(
            Rect.fromLTWH(x + width / 2 - 1, rect.top - 14, 2, 14),
            near,
          );
          final blink = 0.5 + 0.5 * math.sin(t * math.pi * 1.6 + i);
          canvas.drawCircle(
            Offset(x + width / 2, rect.top - 15),
            2,
            Paint()..color = const Color(0xFFFF3B5C).withValues(alpha: blink),
          );
        }
        for (var wy = rect.top + 8; wy < horizon - 6; wy += 9) {
          for (var wx = x + 5; wx < x + width - 5; wx += 7) {
            final key = _hash(wx.round(), wy.round());
            final lit = key % 5 == 0;
            final flicker = _hash(key, tick) % 23 == 0;
            if (lit != flicker) {
              window.color = const Color(
                0xFFFFC86B,
              ).withValues(alpha: 0.35 + (key % 40) / 100);
              canvas.drawRect(Rect.fromLTWH(wx, wy, 3, 4), window);
            }
          }
        }
      }
      x += width + 3;
    }
  }

  void _paintWater(Canvas canvas, Size size, double horizon) {
    final water = Rect.fromLTRB(0, horizon, size.width, size.height);
    canvas.drawRect(
      water,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3A0F4E), Color(0xFF0C0416)],
        ).createShader(water),
    );
    final center = size.width * 0.5;
    for (var i = 0; i < 16; i++) {
      final y = horizon + 6 + i * i * 1.6 + i * 4;
      if (y > size.height * 0.84) break;
      final shimmer = math.sin(
        2 * math.pi * t / coastLoopSeconds * 4 + i * 1.3,
      );
      final width = size.width * (0.5 - i * 0.022) * (1 + 0.12 * shimmer);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(center + 6 * shimmer, y),
            width: width,
            height: 2.5 + i * 0.2,
          ),
          const Radius.circular(2),
        ),
        Paint()
          ..color = Color.lerp(
            _sunTop,
            _sunBottom,
            i / 12,
          )!.withValues(alpha: 0.55 * (1 - i / 16)),
      );
    }
  }

  void _paintBridge(Canvas canvas, double w, double horizon) {
    final deck = horizon + 70;
    final dark = Paint()..color = const Color(0xFF0A0312);
    canvas.drawRect(Rect.fromLTWH(0, deck, w, 16), dark);
    for (var x = 20.0; x < w; x += 70) {
      canvas.drawRect(Rect.fromLTWH(x, deck + 16, 8, 60), dark);
    }
    final rail = Paint()
      ..color = _neon.withValues(alpha: 0.5)
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(0, deck - 7), Offset(w, deck - 7), rail);
    for (var x = 0.0; x < w; x += 12) {
      canvas.drawLine(Offset(x, deck - 7), Offset(x, deck), rail);
    }

    for (var car = 0; car < coastCars; car++) {
      final east = car.isEven;
      final p = coastCarAt(car, t);
      final span = w + 240;
      final x = east ? p * span - 120 : w + 120 - p * span;
      final y = deck + (east ? 4.0 : 10.0);
      final color = east ? const Color(0xFFFFF4D6) : const Color(0xFFFF3B47);
      final tail = east ? -70.0 : 70.0;
      final trail = Rect.fromPoints(
        Offset(x + tail, y - 1.2),
        Offset(x, y + 1.2),
      );
      canvas.drawRect(
        trail,
        Paint()
          ..shader = LinearGradient(
            begin: east ? Alignment.centerLeft : Alignment.centerRight,
            end: east ? Alignment.centerRight : Alignment.centerLeft,
            colors: [color.withValues(alpha: 0), color],
          ).createShader(trail),
      );
      canvas.drawCircle(
        Offset(x, y),
        2.2,
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
  }

  void _paintPalms(Canvas canvas, Size size) {
    _palm(canvas, Offset(size.width * 0.06, size.height), 330, 0.16, 0);
    _palm(canvas, Offset(size.width * 0.2, size.height), 250, 0.05, 1);
    _palm(canvas, Offset(size.width * 0.96, size.height), 300, -0.14, 2);
  }

  void _palm(Canvas canvas, Offset base, double height, double lean, int id) {
    final sway = coastSwayAt(id, t);
    final ink = Paint()..color = const Color(0xFF07020C);
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(lean + sway * 0.4);
    final top = Offset(height * 0.12, -height);
    final trunk = Path()
      ..moveTo(-9, 0)
      ..quadraticBezierTo(height * 0.14 - 9, -height * 0.5, top.dx - 4, top.dy)
      ..lineTo(top.dx + 4, top.dy)
      ..quadraticBezierTo(height * 0.14 + 9, -height * 0.5, 9, 0)
      ..close();
    canvas.drawPath(trunk, ink);
    canvas.translate(top.dx, top.dy);
    canvas.rotate(sway);
    for (var f = 0; f < 8; f++) {
      final angle = -math.pi + f * math.pi / 7 + (f.isEven ? 0.08 : -0.05);
      final length = height * (0.36 + 0.06 * (f % 3));
      final droop = length * 0.45;
      final tip = Offset.fromDirection(angle, length) + Offset(0, droop);
      final control =
          Offset.fromDirection(angle, length * 0.55) - Offset(0, length * 0.12);
      final normal = Offset.fromDirection(angle + math.pi / 2, 9);
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(
          control.dx + normal.dx,
          control.dy + normal.dy,
          tip.dx,
          tip.dy,
        )
        ..quadraticBezierTo(
          control.dx - normal.dx,
          control.dy - normal.dy,
          0,
          0,
        )
        ..close();
      canvas.drawPath(leaf, ink);
    }
    canvas.drawCircle(Offset.zero, 10, ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CoastPainter oldDelegate) => t != oldDelegate.t;
}
