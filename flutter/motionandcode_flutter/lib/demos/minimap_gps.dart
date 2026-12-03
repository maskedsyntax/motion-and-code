import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const MinimapGpsApp());

class MinimapGpsApp extends StatelessWidget {
  const MinimapGpsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF07080D),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const MinimapGpsDemo(),
    );
  }
}

const mapLoopSeconds = 12.0;
const mapRevealT = 0.25;
const mapDriveT = 0.9;
const mapArriveT = 8.6;
const mapBannerT = 8.9;
const mapPayT = 9.2;
const mapLeaveT = 11.0;
const mapFadeT = 11.6;
const mapStartCash = 1204550;
const mapReward = 25000;
const mapRoute = [
  Offset(0, 0),
  Offset(0, -360),
  Offset(240, -360),
  Offset(240, -600),
  Offset(600, -600),
  Offset(600, -840),
  Offset(840, -840),
];
const mapStreets = [
  'PALM AVE',
  'HARBOR ST',
  'CORAL WAY',
  'BAYSHORE BLVD',
  'SUNSET DR',
  'OCEAN TER',
];

const _purple = Color(0xFFB35CFF);
const _gold = Color(0xFFFFD25A);
const _cash = Color(0xFF7CF29A);
const _block = 120.0;
const _coast = 960.0;
const _mapRadius = 160.0;

double _seg(double t, double start, double end) =>
    ((t - start) / (end - start)).clamp(0.0, 1.0);

int _hash(int a, int b) {
  var h = a * 374761393 + b * 668265263;
  h = (h ^ (h >> 13)) * 1274126177;
  return (h ^ (h >> 16)) & 0x7fffffff;
}

final double mapRouteLength = [
  for (var i = 1; i < mapRoute.length; i++)
    (mapRoute[i] - mapRoute[i - 1]).distance,
].reduce((a, b) => a + b);

Offset mapPointAt(double s) {
  var left = s.clamp(0.0, mapRouteLength);
  for (var i = 1; i < mapRoute.length; i++) {
    final a = mapRoute[i - 1];
    final b = mapRoute[i];
    final length = (b - a).distance;
    if (left <= length) return Offset.lerp(a, b, left / length)!;
    left -= length;
  }
  return mapRoute.last;
}

int mapSegmentAt(double s) {
  var left = s.clamp(0.0, mapRouteLength);
  for (var i = 1; i < mapRoute.length; i++) {
    final length = (mapRoute[i] - mapRoute[i - 1]).distance;
    if (left < length) return i - 1;
    left -= length;
  }
  return mapRoute.length - 2;
}

double mapDistanceAt(double t) =>
    mapRouteLength *
    Curves.easeInOutSine.transform(_seg(t, mapDriveT, mapArriveT));

({Offset position, double heading}) mapCarAt(double t) {
  final s = mapDistanceAt(t);
  final behind = mapPointAt(s - 16);
  final ahead = mapPointAt(s + 16);
  final heading = s + 16 >= mapRouteLength
      ? (mapRoute.last - mapRoute[mapRoute.length - 2]).direction
      : (ahead - behind).direction;
  final position = s < 16 || s > mapRouteLength - 16
      ? mapPointAt(s)
      : Offset.lerp(behind, ahead, 0.5)!;
  return (position: position, heading: heading);
}

String mapStreetAt(double t) => mapStreets[mapSegmentAt(mapDistanceAt(t))];

double mapMilesLeftAt(double t) =>
    (mapRouteLength - mapDistanceAt(t)) / mapRouteLength * 1.4;

int mapCashAt(double t) =>
    mapStartCash +
    (mapReward * Curves.easeOutCubic.transform(_seg(t, mapPayT, 10.4))).round();

double mapBannerAt(double t) =>
    _seg(t, mapBannerT, mapBannerT + 0.35) * (1 - _seg(t, mapLeaveT, 11.35));

double mapDarkAt(double t) =>
    math.max(1 - _seg(t, 0, 0.35), _seg(t, mapFadeT, mapLoopSeconds));

class MinimapGpsDemo extends StatefulWidget {
  const MinimapGpsDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<MinimapGpsDemo> createState() => _MinimapGpsDemoState();
}

class _MinimapGpsDemoState extends State<MinimapGpsDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cycle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 12000),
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
          final t = _cycle.value * mapLoopSeconds;
          final banner = mapBannerAt(t);
          final arrived = t >= mapArriveT;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 44, 24, 32),
              child: Column(
                children: [
                  const Text(
                    'MOTION / 029',
                    style: TextStyle(
                      color: _purple,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.8,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'TAKE THE\nLONG WAY.',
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
                    'One route. One rotating canvas.',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '\$${_grouped(mapCashAt(t))}',
                      key: const Key('map-cash'),
                      style: const TextStyle(
                        color: _cash,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        letterSpacing: -0.5,
                        fontFeatures: [FontFeature.tabularFigures()],
                        shadows: [Shadow(color: Colors.black, blurRadius: 6)],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Semantics(
                    label: 'Minimap',
                    value: arrived
                        ? 'Arrived'
                        : '${mapMilesLeftAt(t).toStringAsFixed(1)} miles to go',
                    child: GestureDetector(
                      key: const Key('map-scene'),
                      behavior: HitTestBehavior.opaque,
                      onTap: _restart,
                      child: SizedBox.square(
                        dimension: _mapRadius * 2 + 12,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size.square(_mapRadius * 2 + 12),
                              painter: _MinimapPainter(t: t, reduced: reduced),
                            ),
                            if (banner > 0)
                              Opacity(
                                opacity: banner,
                                child: Transform.scale(
                                  scale:
                                      0.8 +
                                      0.2 *
                                          Curves.easeOutBack.transform(banner),
                                  child: _Banner(t: t),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Text(
                        arrived ? 'DESTINATION' : mapStreetAt(t),
                        key: const Key('map-street'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.4,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        arrived
                            ? 'ARRIVED'
                            : '${mapMilesLeftAt(t).toStringAsFixed(1)} MI',
                        style: const TextStyle(
                          color: _purple,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.4,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Text(
                    'ROTATE  ·  TRACE  ·  ARRIVE',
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
          );
        },
      ),
    );
  }
}

String _grouped(int n) {
  final digits = '$n';
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return out.toString();
}

class _Banner extends StatelessWidget {
  const _Banner({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    final paid = mapCashAt(t) - mapStartCash;
    return Container(
      key: const Key('map-banner'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18),
      color: Colors.black.withValues(alpha: 0.82),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'JOB COMPLETE',
            style: TextStyle(
              color: _gold,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -1,
              height: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '+\$${_grouped(paid)}',
            style: const TextStyle(
              color: _cash,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _MinimapPainter extends CustomPainter {
  const _MinimapPainter({required this.t, required this.reduced});

  final double t;
  final bool reduced;

  static const _pois = [
    (Offset(-180, -240), Color(0xFF5AC8FA)),
    (Offset(360, -120), Color(0xFFFF6B8B)),
    (Offset(480, -720), Color(0xFF5AC8FA)),
    (Offset(120, -960), Color(0xFFFF6B8B)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final car = mapCarAt(t);
    final rotation = reduced ? 0.0 : -math.pi / 2 - car.heading;
    final zoom =
        0.62 - 0.16 * Curves.easeInOutCubic.transform(_seg(t, 8.3, 9.4));
    final disc = Rect.fromCircle(center: c, radius: _mapRadius);

    canvas.drawCircle(
      c.translate(0, 8),
      _mapRadius + 2,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    canvas.save();
    canvas.clipPath(Path()..addOval(disc));
    canvas.drawRect(disc, Paint()..color = const Color(0xFF0E2A44));

    canvas.translate(c.dx, c.dy);
    canvas.rotate(rotation);
    canvas.scale(zoom);
    canvas.translate(-car.position.dx, -car.position.dy);

    final view = _mapRadius / zoom + _block;
    _paintCity(canvas, car.position, view);
    _paintRoute(canvas);
    _paintPois(canvas);
    canvas.restore();

    _paintDestination(canvas, c, car.position, rotation, zoom);
    _paintCar(canvas, c);
    _paintRim(canvas, c, rotation);

    final dark = mapDarkAt(t);
    if (dark > 0) {
      canvas.drawCircle(
        c,
        _mapRadius + 6,
        Paint()..color = const Color(0xFF07080D).withValues(alpha: dark),
      );
    }
  }

  void _paintCity(Canvas canvas, Offset focus, double view) {
    final land = Rect.fromLTRB(
      focus.dx - view,
      focus.dy - view,
      math.min(focus.dx + view, _coast),
      focus.dy + view,
    );
    if (land.width <= 0) return;

    final shore = Path()..moveTo(_coast, focus.dy - view);
    for (var y = focus.dy - view; y <= focus.dy + view; y += 20) {
      shore.lineTo(_coast + 10 * math.sin(y / 70), y);
    }
    shore
      ..lineTo(land.left, focus.dy + view)
      ..lineTo(land.left, focus.dy - view)
      ..close();
    canvas.drawPath(
      shore.shift(const Offset(14, 0)),
      Paint()..color = const Color(0xFFE8C98F).withValues(alpha: 0.75),
    );
    canvas.drawPath(shore, Paint()..color = const Color(0xFF3A3F52));

    final x0 = ((focus.dx - view) / _block).floor();
    final x1 = ((focus.dx + view) / _block).ceil();
    final y0 = ((focus.dy - view) / _block).floor();
    final y1 = ((focus.dy + view) / _block).ceil();
    for (var gx = x0; gx < x1; gx++) {
      for (var gy = y0; gy < y1; gy++) {
        final left = gx * _block;
        if (left + _block > _coast - 8) continue;
        final h = _hash(gx, gy);
        final inset = gx % 3 == 0 ? 15.0 : 11.0;
        final rect = Rect.fromLTWH(
          left + inset,
          gy * _block + 11,
          _block - inset - 11,
          _block - 22,
        );
        final park = h % 9 == 0;
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          Paint()
            ..color = park
                ? const Color(0xFF2F5A3F)
                : Color.lerp(
                    const Color(0xFF1C1F2B),
                    const Color(0xFF262A39),
                    (h % 100) / 100,
                  )!,
        );
        if (!park && h % 4 == 0) {
          canvas.drawLine(
            rect.centerLeft,
            rect.centerRight,
            Paint()
              ..color = const Color(0xFF3A3F52)
              ..strokeWidth = 7,
          );
        }
      }
    }
  }

  void _paintRoute(Canvas canvas) {
    final reveal = Curves.easeInOutCubic.transform(
      _seg(t, mapRevealT, mapDriveT),
    );
    if (reveal <= 0) return;
    final s = mapDistanceAt(t);
    final path = Path()..moveTo(mapRoute.first.dx, mapRoute.first.dy);
    for (final p in mapRoute.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    final metric = path.computeMetrics().first;
    final end = s + (mapRouteLength - s) * reveal;
    if (end - s < 1) return;
    final ahead = metric.extractPath(s, end);
    canvas.drawPath(
      ahead,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF3B1466),
    );
    canvas.drawPath(
      ahead,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = _purple,
    );
  }

  void _paintPois(Canvas canvas) {
    for (final (p, color) in _pois) {
      canvas.drawCircle(p, 14, Paint()..color = Colors.black54);
      canvas.drawCircle(p, 10, Paint()..color = color);
    }
  }

  void _paintDestination(
    Canvas canvas,
    Offset c,
    Offset focus,
    double rotation,
    double zoom,
  ) {
    final world = (mapRoute.last - focus) * zoom;
    var screen = Offset.fromDirection(
      world.direction + rotation,
      world.distance,
    );
    final edge = _mapRadius - 16;
    final onRim = screen.distance > edge;
    if (onRim) screen = Offset.fromDirection(screen.direction, edge);
    final p = c + screen;
    final pulse = (t * 1.25) % 1;
    canvas.drawCircle(
      p,
      9 + 18 * pulse,
      Paint()..color = _gold.withValues(alpha: 0.5 * (1 - pulse)),
    );
    canvas.drawCircle(p, 10, Paint()..color = const Color(0xFF1A1400));
    canvas.drawCircle(p, 7, Paint()..color = _gold);
  }

  void _paintCar(Canvas canvas, Offset c) {
    final arrow = Path()
      ..moveTo(c.dx, c.dy - 13)
      ..lineTo(c.dx + 9, c.dy + 10)
      ..lineTo(c.dx, c.dy + 5)
      ..lineTo(c.dx - 9, c.dy + 10)
      ..close();
    canvas.drawPath(
      arrow.shift(const Offset(0, 2)),
      Paint()
        ..color = Colors.black54
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawPath(arrow, Paint()..color = Colors.white);
    canvas.drawPath(
      arrow,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF07080D),
    );
  }

  void _paintRim(Canvas canvas, Offset c, double rotation) {
    canvas.drawCircle(
      c,
      _mapRadius + 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = const Color(0xFF07080D),
    );
    canvas.drawCircle(
      c,
      _mapRadius + 5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.25),
    );
    final north = c + Offset.fromDirection(-math.pi / 2 + rotation, _mapRadius);
    canvas.drawCircle(north, 11, Paint()..color = const Color(0xFF07080D));
    final label = TextPainter(
      text: const TextSpan(
        text: 'N',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, north - Offset(label.width / 2, label.height / 2));
  }

  @override
  bool shouldRepaint(_MinimapPainter oldDelegate) =>
      t != oldDelegate.t || reduced != oldDelegate.reduced;
}
