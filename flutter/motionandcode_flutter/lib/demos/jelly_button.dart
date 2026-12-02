import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

void main() => runApp(const JellyButtonApp());

class JellyButtonApp extends StatelessWidget {
  const JellyButtonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF12060C),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const JellyButtonDemo(),
    );
  }
}

const jellyLoopSeconds = 8.0;
const jellyScriptedTaps = [0.9, 3.4, 5.0, 5.32, 5.64];
const jellyPressSeconds = 0.16;
const jellyComboGap = 0.6;

@immutable
class JellyPose {
  const JellyPose({
    required this.squash,
    required this.energy,
    required this.shear,
    required this.ripplePhase,
  });

  static const rest = JellyPose(squash: 0, energy: 0, shear: 0, ripplePhase: 0);

  final double squash;
  final double energy;
  final double shear;
  final double ripplePhase;

  double get scaleX => 1 + squash * 0.34;
  double get scaleY => 1 - squash * 0.42;
}

JellyPose jellyPoseAt(double now, List<double> taps) {
  var squash = 0.0;
  var energy = 0.0;
  var shear = 0.0;
  for (final tap in taps) {
    final age = now - tap;
    if (age < 0 || age > 4) continue;
    if (age < jellyPressSeconds) {
      squash += math.sin(age / jellyPressSeconds * math.pi / 2) * 0.55;
      energy += 0.4;
      continue;
    }
    final released = age - jellyPressSeconds;
    final decay = math.exp(-released * 3.1);
    squash += 0.55 * math.cos(released * 17) * decay;
    energy += decay;
    shear += math.sin(released * 11 + 0.6) * decay;
  }
  return JellyPose(
    squash: squash.clamp(-0.6, 0.85),
    energy: energy.clamp(0, 1.6),
    shear: shear.clamp(-1.4, 1.4),
    ripplePhase: now * 13,
  );
}

int jellyComboAt(double now, List<double> taps) {
  final past = taps.where((tap) => tap <= now).toList()..sort();
  if (past.isEmpty) return 0;
  var combo = 1;
  for (var i = past.length - 1; i > 0; i--) {
    if (past[i] - past[i - 1] > jellyComboGap) break;
    combo++;
  }
  return combo;
}

String jellyStatusAt(double now, List<double> taps) {
  final past = taps.where((tap) => tap <= now);
  if (past.isEmpty) return 'POKE IT';
  final last = past.reduce(math.max);
  final age = now - last;
  if (age > 2.4) return 'POKE IT';
  final combo = jellyComboAt(now, taps);
  if (combo >= 2) return 'JIGGLE COMBO ×$combo';
  if (age < jellyPressSeconds) return 'SQUISH';
  return 'WOBBLING';
}

class JellyButtonDemo extends StatefulWidget {
  const JellyButtonDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<JellyButtonDemo> createState() => _JellyButtonDemoState();
}

class _JellyButtonDemoState extends State<JellyButtonDemo>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _now = 0;
  final List<double> _userTaps = [];
  int _tapCount = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      setState(() => _now = elapsed.inMicroseconds / 1e6);
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  List<double> get _taps {
    if (!widget.autoPlay) return _userTaps;
    final loop = (_now / jellyLoopSeconds).floor();
    return [
      for (final start in [loop - 1, loop])
        if (start >= 0)
          for (final tap in jellyScriptedTaps) start * jellyLoopSeconds + tap,
      ..._userTaps,
    ];
  }

  int get _scriptedCount {
    if (!widget.autoPlay) return 0;
    final loop = (_now / jellyLoopSeconds).floor();
    final inLoop = _now - loop * jellyLoopSeconds;
    return loop * jellyScriptedTaps.length +
        jellyScriptedTaps.where((tap) => tap <= inLoop).length;
  }

  void _poke() {
    setState(() {
      _userTaps.add(_now);
      _userTaps.removeWhere((tap) => _now - tap > 5);
      _tapCount++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final taps = _taps;
    final pose = reduced ? JellyPose.rest : jellyPoseAt(_now, taps);
    final status = jellyStatusAt(_now, taps);
    final count = _scriptedCount + _tapCount;
    final lastTap = taps
        .where((tap) => tap <= _now)
        .fold<double>(-99, math.max);
    final flash = reduced
        ? (1 - ((_now - lastTap) / 0.3)).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, 0.15),
                radius: 1.05,
                colors: [Color(0xFF3A0F22), Color(0xFF0D0408)],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 44, 24, 32),
              child: Column(
                children: [
                  const Text(
                    'MOTION / 025',
                    style: TextStyle(
                      color: Color(0xFFFF7BB5),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.8,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'WOBBLE\nRESPONSIBLY.',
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
                    'Soft on the outside. Softer on the inside.',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                  const Spacer(),
                  Semantics(
                    button: true,
                    label: 'Jelly button',
                    value: '$count pokes',
                    child: GestureDetector(
                      key: const Key('jelly-button'),
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (_) => _poke(),
                      child: CustomPaint(
                        key: const Key('jelly-scene'),
                        size: const Size(330, 300),
                        painter: _JellyPainter(pose: pose, flash: flash),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    status,
                    key: const Key('jelly-status'),
                    style: TextStyle(
                      color: status == 'POKE IT'
                          ? Colors.white38
                          : const Color(0xFFFF7BB5),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$count',
                    key: const Key('jelly-count'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'TAP  ·  SQUISH  ·  WOBBLE',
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

class _JellyPainter extends CustomPainter {
  const _JellyPainter({required this.pose, required this.flash});

  final JellyPose pose;
  final double flash;

  static const _width = 250.0;
  static const _height = 124.0;
  static const _outline = 96;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Offset(size.width / 2, size.height * 0.72);
    final bodyCenter = base.translate(0, -_height / 2);

    final plate = Rect.fromCenter(
      center: base.translate(0, 6),
      width: _width * 1.18 * pose.scaleX,
      height: 26,
    );
    canvas.drawOval(
      plate,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawOval(
      plate.deflate(4),
      Paint()..color = const Color(0xFFFF7BB5).withValues(alpha: 0.08),
    );

    final outline = _deformedOutline(bodyCenter, base);
    canvas.drawPath(
      outline,
      Paint()
        ..color = const Color(0xFFFF2E7E).withValues(alpha: 0.45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 26 + pose.energy * 12),
    );
    canvas.drawPath(
      outline,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(const Color(0xFFFF9CC8), Colors.white, flash * 0.5)!,
            const Color(0xFFF0417F),
            const Color(0xFFB8155A),
          ],
          stops: const [0, 0.55, 1],
        ).createShader(outline.getBounds()),
    );

    canvas.save();
    canvas.clipPath(outline);
    canvas.translate(base.dx, base.dy);
    canvas.transform(_bodyMatrix().storage);
    canvas.translate(-base.dx, -base.dy);
    _paintInterior(canvas, bodyCenter);
    canvas.restore();

    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: 0.4),
    );
  }

  Matrix4 _bodyMatrix() => Matrix4.identity()
    ..setEntry(0, 1, pose.shear * 0.16)
    ..scaleByDouble(pose.scaleX, pose.scaleY, 1, 1);

  Path _deformedOutline(Offset center, Offset base) {
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: _width, height: _height),
      const Radius.circular(_height / 2),
    );
    final points = <Offset>[];
    for (var i = 0; i < _outline; i++) {
      final p = _pillPoint(body, i / _outline);
      final up = base.dy - p.dy;
      final x =
          base.dx + (p.dx - base.dx) * pose.scaleX + pose.shear * 0.16 * -up;
      final y = base.dy - up * pose.scaleY;
      final angle = (p - center).direction;
      final lift = (up / _height).clamp(0.0, 1.0);
      final ripple =
          math.sin(angle * 4 + pose.ripplePhase) * pose.energy * 5 * lift;
      points.add(Offset(x, y) + Offset.fromDirection(angle, ripple));
    }
    final path = Path();
    final start = Offset.lerp(points.last, points.first, 0.5)!;
    path.moveTo(start.dx, start.dy);
    for (var i = 0; i < points.length; i++) {
      final control = points[i];
      final next = points[(i + 1) % points.length];
      final mid = Offset.lerp(control, next, 0.5)!;
      path.quadraticBezierTo(control.dx, control.dy, mid.dx, mid.dy);
    }
    return path..close();
  }

  Offset _pillPoint(RRect body, double u) {
    final r = body.tlRadiusX;
    final straight = body.width - 2 * r;
    final arc = math.pi * r;
    final total = 2 * straight + 2 * arc;
    var d = u * total;
    final left = body.left + r;
    final right = body.right - r;
    final cy = body.center.dy;
    if (d < straight) return Offset(left + d, body.top);
    d -= straight;
    if (d < arc) {
      return Offset(right, cy) + Offset.fromDirection(-math.pi / 2 + d / r, r);
    }
    d -= arc;
    if (d < straight) return Offset(right - d, body.bottom);
    d -= straight;
    return Offset(left, cy) + Offset.fromDirection(math.pi / 2 + d / r, r);
  }

  void _paintInterior(Canvas canvas, Offset center) {
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(-52, -30),
        width: 96,
        height: 28,
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(70, -36), width: 20, height: 9),
      Paint()..color = Colors.white.withValues(alpha: 0.6),
    );
    for (final bubble in const [
      (Offset(-80, 22), 6.0),
      (Offset(-62, 34), 3.5),
      (Offset(88, 16), 4.5),
      (Offset(64, 30), 2.5),
      (Offset(10, 40), 3.0),
    ]) {
      final p = center + bubble.$1;
      canvas.drawCircle(
        p,
        bubble.$2,
        Paint()..color = Colors.white.withValues(alpha: 0.28),
      );
      canvas.drawCircle(
        p.translate(-bubble.$2 * 0.3, -bubble.$2 * 0.3),
        bubble.$2 * 0.35,
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      );
    }
    final label = TextPainter(
      text: const TextSpan(
        text: 'POKE ME',
        style: TextStyle(
          color: Color(0xFF5A0828),
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: 3,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, center - Offset(label.width / 2, label.height / 2 - 4));
  }

  @override
  bool shouldRepaint(covariant _JellyPainter oldDelegate) =>
      pose != oldDelegate.pose || flash != oldDelegate.flash;
}
