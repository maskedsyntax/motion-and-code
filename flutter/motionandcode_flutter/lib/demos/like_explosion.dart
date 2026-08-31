import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const LikeExplosionApp());

class LikeExplosionApp extends StatelessWidget {
  const LikeExplosionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF16070E),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const LikeExplosionDemo(),
    );
  }
}

class LikeExplosionDemo extends StatefulWidget {
  const LikeExplosionDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<LikeExplosionDemo> createState() => _LikeExplosionDemoState();
}

class _LikeExplosionDemoState extends State<LikeExplosionDemo>
    with TickerProviderStateMixin {
  late final AnimationController _burst;
  late final AnimationController _ambient;
  Timer? _autoTimer;
  bool _liked = false;

  @override
  void initState() {
    super.initState();
    _burst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..addListener(() => setState(() {}));
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    if (widget.autoPlay) {
      _autoTimer = Timer(const Duration(milliseconds: 1200), _toggleLike);
    }
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _burst.dispose();
    _ambient.dispose();
    super.dispose();
  }

  void _toggleLike() {
    if (!mounted || _burst.isAnimating) return;
    _autoTimer?.cancel();
    final next = !_liked;
    setState(() => _liked = next);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    if (reduceMotion) {
      _burst.value = next ? 1 : 0;
      setState(() {});
      _scheduleAuto();
      return;
    }

    final future = next
        ? _burst.forward(from: 0)
        : _burst.animateBack(
            0,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
          );
    future.whenComplete(_scheduleAuto);
  }

  void _scheduleAuto() {
    if (!mounted || !widget.autoPlay) return;
    _autoTimer = Timer(
      Duration(milliseconds: _liked ? 1900 : 1300),
      _toggleLike,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _burst.value;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, 0.05),
                radius: 1.05,
                colors: [Color(0xFF35101F), Color(0xFF10050A)],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 44, 24, 32),
              child: Column(
                children: [
                  const Text(
                    'MOTION / 019',
                    style: TextStyle(
                      color: Color(0xFFFF769F),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.8,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'LOVE, BUT\nLOUDER.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      height: 0.88,
                      fontSize: 47,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.7,
                    ),
                  ),
                  const Spacer(),
                  AnimatedBuilder(
                    animation: _ambient,
                    builder: (context, child) {
                      final pulse = _liked
                          ? 1.0
                          : 1 + math.sin(_ambient.value * math.pi) * 0.025;
                      return Transform.scale(scale: pulse, child: child);
                    },
                    child: Semantics(
                      button: true,
                      toggled: _liked,
                      label: 'Like',
                      value: _liked ? 'Liked' : 'Not liked',
                      child: GestureDetector(
                        key: const Key('like-explosion-button'),
                        onTap: _toggleLike,
                        child: CustomPaint(
                          key: const Key('like-explosion-particles'),
                          size: const Size(330, 310),
                          painter: _LikeExplosionPainter(
                            progress: p,
                            liked: _liked,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _liked ? 'LOVE SENT' : 'TAP THE HEART',
                    key: const Key('like-explosion-status'),
                    style: TextStyle(
                      color: _liked ? const Color(0xFFFF87A9) : Colors.white38,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3.1,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'ONE HEART  ·  MANY FEELINGS',
                    style: TextStyle(
                      color: Colors.white30,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.7,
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

class _LikeExplosionPainter extends CustomPainter {
  const _LikeExplosionPainter({required this.progress, required this.liked});

  final double progress;
  final bool liked;

  static const _colors = [
    Color(0xFFFF4778),
    Color(0xFFFF86A5),
    Color(0xFFFFC2D2),
    Color(0xFFFFB45C),
    Color(0xFFB99AFF),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final burst = Curves.easeOutCubic.transform(
      const Interval(0.08, 0.72).transform(progress),
    );
    final fade = 1 - const Interval(0.48, 0.9).transform(progress);
    final heartIn = Curves.elasticOut.transform(
      const Interval(0, 0.58).transform(progress),
    );

    canvas.drawCircle(
      center,
      74 + progress * 18,
      Paint()
        ..color = const Color(
          0xFFFF4778,
        ).withValues(alpha: 0.08 + progress * 0.1),
    );
    canvas.drawCircle(
      center,
      94 + burst * 58,
      Paint()
        ..color = const Color(
          0xFFFF769F,
        ).withValues(alpha: (0.28 * fade).clamp(0, 1))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    if (progress > 0.04 && progress < 0.94) {
      for (var i = 0; i < 28; i++) {
        final angle = i * math.pi * 2 / 28 + (i % 3 - 1) * 0.09;
        final distance = 62 + burst * (58 + (i % 5) * 16);
        final wobble = math.sin(progress * math.pi * 4 + i) * 7;
        final position =
            center +
            Offset(
              math.cos(angle) * distance + math.sin(angle) * wobble,
              math.sin(angle) * distance - math.cos(angle) * wobble,
            );
        final particleOpacity = (fade * (0.65 + i % 3 * 0.15))
            .clamp(0, 1)
            .toDouble();
        final color = _colors[i % _colors.length].withValues(
          alpha: particleOpacity,
        );
        final scale = (0.45 + (i % 4) * 0.17) * (0.4 + burst * 0.6);
        if (i % 3 == 0) {
          _drawHeart(canvas, position, 10 * scale, color);
        } else {
          canvas.drawCircle(position, 4.5 * scale, Paint()..color = color);
        }
      }
    }

    final idleScale = liked ? 1.0 : 0.86;
    final scale = idleScale + heartIn * (liked ? 0.14 : 0);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawShadow(
      _heartPath(center, 66),
      const Color(0xFFFF245F).withValues(alpha: liked ? 0.75 : 0.25),
      liked ? 28 : 12,
      false,
    );
    if (liked) {
      canvas.drawPath(
        _heartPath(center, 66),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF8EAD), Color(0xFFFF245F)],
          ).createShader(Rect.fromCircle(center: center, radius: 75)),
      );
    } else {
      canvas.drawPath(
        _heartPath(center, 66),
        Paint()
          ..color = const Color(0xFFFF6B95)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.restore();

    if (liked) {
      final shine = Path()
        ..moveTo(center.dx - 28, center.dy - 28)
        ..quadraticBezierTo(
          center.dx - 15,
          center.dy - 42,
          center.dx - 2,
          center.dy - 31,
        );
      canvas.drawPath(
        shine,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawHeart(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawPath(_heartPath(center, radius), Paint()..color = color);
  }

  Path _heartPath(Offset center, double radius) {
    final path = Path()..moveTo(center.dx, center.dy + radius * 0.78);
    path.cubicTo(
      center.dx - radius * 1.15,
      center.dy + radius * 0.12,
      center.dx - radius * 0.9,
      center.dy - radius * 0.72,
      center.dx - radius * 0.38,
      center.dy - radius * 0.58,
    );
    path.cubicTo(
      center.dx - radius * 0.13,
      center.dy - radius * 0.52,
      center.dx,
      center.dy - radius * 0.32,
      center.dx,
      center.dy - radius * 0.18,
    );
    path.cubicTo(
      center.dx,
      center.dy - radius * 0.32,
      center.dx + radius * 0.13,
      center.dy - radius * 0.52,
      center.dx + radius * 0.38,
      center.dy - radius * 0.58,
    );
    path.cubicTo(
      center.dx + radius * 0.9,
      center.dy - radius * 0.72,
      center.dx + radius * 1.15,
      center.dy + radius * 0.12,
      center.dx,
      center.dy + radius * 0.78,
    );
    return path..close();
  }

  @override
  bool shouldRepaint(covariant _LikeExplosionPainter oldDelegate) =>
      progress != oldDelegate.progress || liked != oldDelegate.liked;
}
