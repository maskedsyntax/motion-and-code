import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

void main() => runApp(const MagneticButtonApp());

class MagneticButtonApp extends StatelessWidget {
  const MagneticButtonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF071014),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const MagneticButtonDemo(),
    );
  }
}

class MagneticButtonDemo extends StatefulWidget {
  const MagneticButtonDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<MagneticButtonDemo> createState() => _MagneticButtonDemoState();
}

class _MagneticButtonDemoState extends State<MagneticButtonDemo>
    with TickerProviderStateMixin {
  late final AnimationController _returnController;
  late final AnimationController _showcase;
  Timer? _resumeTimer;
  Offset _offset = Offset.zero;
  Offset _releaseOffset = Offset.zero;
  bool _interacting = false;

  @override
  void initState() {
    super.initState();
    _returnController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 850),
        )..addListener(() {
          final t = Curves.elasticOut.transform(_returnController.value);
          setState(
            () => _offset = Offset.lerp(_releaseOffset, Offset.zero, t)!,
          );
        });
    _showcase =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 3800),
        )..addListener(() {
          if (!mounted || _interacting || !widget.autoPlay) return;
          final phase = _showcase.value * math.pi * 2;
          setState(() {
            _offset = Offset(
              math.sin(phase) * 31,
              math.sin(phase * 2 - 0.7) * 17,
            );
          });
        });
    if (widget.autoPlay) _showcase.repeat();
  }

  @override
  void dispose() {
    _resumeTimer?.cancel();
    _returnController.dispose();
    _showcase.dispose();
    super.dispose();
  }

  void _pauseShowcase() {
    _resumeTimer?.cancel();
    _showcase.stop();
    _returnController.stop();
    setState(() => _interacting = true);
  }

  void _resumeShowcaseLater() {
    if (!widget.autoPlay) return;
    _resumeTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted || _interacting) return;
      _showcase.repeat();
    });
  }

  Offset _attractionFor(Offset localPosition, Size size) {
    final delta = localPosition - size.center(Offset.zero);
    final attracted = delta * 0.34;
    final distance = attracted.distance;
    if (distance <= 56) return attracted;
    return Offset.fromDirection(attracted.direction, 56);
  }

  void _onPanStart(DragStartDetails details) => _pauseShowcase();

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _offset = _attractionFor(details.localPosition, const Size(330, 280));
    });
  }

  void _onPanEnd(DragEndDetails details) => _snapBack();

  void _onHover(PointerHoverEvent event) {
    if (!_interacting) _pauseShowcase();
    setState(() {
      _offset = _attractionFor(event.localPosition, const Size(330, 280));
    });
  }

  void _snapBack() {
    setState(() => _interacting = false);
    _releaseOffset = _offset;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      setState(() => _offset = Offset.zero);
    } else {
      _returnController.forward(from: 0);
    }
    _resumeShowcaseLater();
  }

  @override
  Widget build(BuildContext context) {
    final attracted = _offset.distance > 3;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, 0.08),
                radius: 1.1,
                colors: [Color(0xFF12323A), Color(0xFF050A0C)],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 44, 24, 32),
              child: Column(
                children: [
                  const Text(
                    'MOTION / 020',
                    style: TextStyle(
                      color: Color(0xFF74E8F4),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.8,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'FEEL THE\nPULL.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      height: 0.88,
                      fontSize: 49,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.8,
                    ),
                  ),
                  const Spacer(),
                  Semantics(
                    button: true,
                    label: 'Magnetic action',
                    value: attracted ? 'Attracted' : 'Resting',
                    hint: 'Move or drag near the button',
                    child: MouseRegion(
                      onHover: _onHover,
                      onExit: (_) => _snapBack(),
                      child: GestureDetector(
                        key: const Key('magnetic-button-field'),
                        behavior: HitTestBehavior.opaque,
                        onPanStart: _onPanStart,
                        onPanUpdate: _onPanUpdate,
                        onPanEnd: _onPanEnd,
                        onPanCancel: _snapBack,
                        child: CustomPaint(
                          key: const Key('magnetic-button-painter'),
                          size: const Size(330, 280),
                          painter: _MagneticButtonPainter(offset: _offset),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    attracted ? 'ATTRACTED' : 'RESTING',
                    key: const Key('magnetic-button-status'),
                    style: TextStyle(
                      color: attracted
                          ? const Color(0xFF74E8F4)
                          : Colors.white38,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3.2,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'DRAG THE FIELD  ·  RELEASE',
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

class _MagneticButtonPainter extends CustomPainter {
  const _MagneticButtonPainter({required this.offset});

  final Offset offset;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = size.center(Offset.zero);
    final center = origin + offset;
    final pull = (offset.distance / 56).clamp(0, 1);

    final gridPaint = Paint()..color = Colors.white.withValues(alpha: 0.13);
    for (var row = 0; row < 7; row++) {
      for (var column = 0; column < 9; column++) {
        final point = Offset(22 + column * 36.0, 24 + row * 38.0);
        final distance = (point - center).distance;
        final influence = (1 - distance / 190).clamp(0, 1);
        final bent = Offset.lerp(
          point,
          center,
          influence * influence * 0.17 * (0.35 + pull * 0.65),
        )!;
        canvas.drawCircle(bent, 1.2 + influence * 1.1, gridPaint);
      }
    }

    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        center,
        72 + i * 21 + pull * 8,
        Paint()
          ..color = const Color(
            0xFF74E8F4,
          ).withValues(alpha: (0.11 - i * 0.025) * (0.4 + pull * 0.6))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    final rect = Rect.fromCenter(center: center, width: 244, height: 88);
    final shape = RRect.fromRectAndRadius(rect, const Radius.circular(44));
    canvas.drawShadow(
      Path()..addRRect(shape),
      const Color(0xFF5DE8F5).withValues(alpha: 0.5),
      28 + pull * 12,
      false,
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE9FDFF), Color(0xFF86EAF2)],
        ).createShader(rect),
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withValues(alpha: 0.78),
    );

    final shine = RRect.fromRectAndRadius(
      Rect.fromLTWH(rect.left + 16, rect.top + 10, rect.width - 32, 20),
      const Radius.circular(16),
    );
    canvas.drawRRect(
      shine,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.48),
            Colors.white.withValues(alpha: 0.02),
          ],
        ).createShader(shine.outerRect),
    );

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'EXPLORE',
        style: TextStyle(
          color: Color(0xFF07181B),
          fontSize: 15,
          fontWeight: FontWeight.w900,
          letterSpacing: 2.6,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2 - 9,
        center.dy - textPainter.height / 2,
      ),
    );
    canvas.drawCircle(
      Offset(center.dx + 75, center.dy),
      13,
      Paint()..color = const Color(0xFF092126),
    );
    canvas.drawPath(
      Path()
        ..moveTo(center.dx + 70, center.dy)
        ..lineTo(center.dx + 79, center.dy)
        ..moveTo(center.dx + 76, center.dy - 4)
        ..lineTo(center.dx + 80, center.dy)
        ..lineTo(center.dx + 76, center.dy + 4),
      Paint()
        ..color = const Color(0xFF9CF5FB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MagneticButtonPainter oldDelegate) =>
      offset != oldDelegate.offset;
}
