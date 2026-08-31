import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const SendButtonRocketApp());

class SendButtonRocketApp extends StatelessWidget {
  const SendButtonRocketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF080A18),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const SendButtonRocketDemo(),
    );
  }
}

class SendButtonRocketDemo extends StatefulWidget {
  const SendButtonRocketDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<SendButtonRocketDemo> createState() => _SendButtonRocketDemoState();
}

class _SendButtonRocketDemoState extends State<SendButtonRocketDemo>
    with TickerProviderStateMixin {
  late final AnimationController _flight;
  late final AnimationController _stars;
  Timer? _autoTimer;
  Timer? _resetTimer;

  @override
  void initState() {
    super.initState();
    _flight = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..addListener(() => setState(() {}));
    _stars = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    if (widget.autoPlay) {
      _autoTimer = Timer(const Duration(milliseconds: 1200), _send);
    }
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _resetTimer?.cancel();
    _flight.dispose();
    _stars.dispose();
    super.dispose();
  }

  void _send() {
    if (!mounted || _flight.isAnimating) return;
    _autoTimer?.cancel();
    _resetTimer?.cancel();
    if (_flight.value >= 0.99) _flight.value = 0;

    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _flight.value = 1;
      setState(() {});
      _scheduleReset();
    } else {
      _flight.forward(from: 0).whenComplete(_scheduleReset);
    }
  }

  void _scheduleReset() {
    if (!mounted) return;
    _resetTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      _flight.value = 0;
      setState(() {});
      if (widget.autoPlay) {
        _autoTimer = Timer(const Duration(milliseconds: 1600), _send);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = _flight.value;
    final status = p < 0.06
        ? 'COMPOSED'
        : p < 0.82
        ? 'IN FLIGHT'
        : 'DELIVERED';

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF161A3A), Color(0xFF070813)],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _stars,
            builder: (context, _) =>
                CustomPaint(painter: _StarFieldPainter(progress: _stars.value)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 44, 24, 32),
              child: Column(
                children: [
                  const Text(
                    'MOTION / 018',
                    style: TextStyle(
                      color: Color(0xFF9FA9FF),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.8,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'SEND IT\nBEYOND.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      height: 0.88,
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.7,
                    ),
                  ),
                  const Spacer(),
                  Semantics(
                    button: true,
                    enabled: !_flight.isAnimating,
                    label: 'Send message',
                    value: status,
                    child: GestureDetector(
                      key: const Key('send-rocket-button'),
                      onTap: _send,
                      child: CustomPaint(
                        key: const Key('send-rocket-flight'),
                        size: const Size(330, 265),
                        painter: _RocketButtonPainter(progress: p),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    status,
                    key: const Key('send-rocket-status'),
                    style: TextStyle(
                      color: p >= 0.82
                          ? const Color(0xFF72F5C3)
                          : Colors.white54,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3.2,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'ONE TAP  ·  ZERO GRAVITY',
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

class _RocketButtonPainter extends CustomPainter {
  const _RocketButtonPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final buttonCenter = Offset(size.width / 2, size.height - 61);
    final compress = Curves.easeOutCubic.transform(
      const Interval(0, 0.1).transform(progress),
    );
    final vanish = Curves.easeInCubic.transform(
      const Interval(0.1, 0.28).transform(progress),
    );
    final delivered = Curves.easeOutBack.transform(
      const Interval(0.78, 1).transform(progress),
    );

    if (progress < 0.32) {
      final width = 252 - compress * 16;
      final height = 76 - compress * 7;
      final rect = Rect.fromCenter(
        center: buttonCenter,
        width: width,
        height: height,
      );
      final shape = RRect.fromRectAndRadius(rect, Radius.circular(height / 2));
      canvas.drawShadow(
        Path()..addRRect(shape),
        const Color(0xFF6977FF).withValues(alpha: 0.55),
        24,
        false,
      );
      canvas.drawRRect(
        shape,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFA7B0FF), Color(0xFF6977FF)],
          ).createShader(rect),
      );
      canvas.drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: 0.55 * (1 - vanish)),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: 'SEND',
          style: TextStyle(
            color: const Color(0xFF090B1D).withValues(alpha: 1 - vanish),
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.7,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(
          buttonCenter.dx - textPainter.width / 2 - 10,
          buttonCenter.dy - textPainter.height / 2,
        ),
      );
      _drawRocket(
        canvas,
        Offset(buttonCenter.dx + 67, buttonCenter.dy),
        -0.12,
        1 - vanish * 0.15,
      );
    }

    if (progress > 0.12 && progress < 0.88) {
      final flight = Curves.easeInOutCubic.transform(
        const Interval(0.12, 0.84).transform(progress),
      );
      final start = Offset(buttonCenter.dx + 68, buttonCenter.dy);
      final control = Offset(size.width * 0.17, size.height * 0.24);
      final end = Offset(size.width + 42, -20);
      final oneMinus = 1 - flight;
      final position = Offset(
        oneMinus * oneMinus * start.dx +
            2 * oneMinus * flight * control.dx +
            flight * flight * end.dx,
        oneMinus * oneMinus * start.dy +
            2 * oneMinus * flight * control.dy +
            flight * flight * end.dy,
      );
      final tangent = Offset(
        2 * oneMinus * (control.dx - start.dx) +
            2 * flight * (end.dx - control.dx),
        2 * oneMinus * (control.dy - start.dy) +
            2 * flight * (end.dy - control.dy),
      );
      final angle = math.atan2(tangent.dy, tangent.dx);

      final trail = Path()..moveTo(start.dx, start.dy);
      for (var i = 1; i <= 24; i++) {
        final t = flight * i / 24;
        final u = 1 - t;
        trail.lineTo(
          u * u * start.dx + 2 * u * t * control.dx + t * t * end.dx,
          u * u * start.dy + 2 * u * t * control.dy + t * t * end.dy,
        );
      }
      canvas.drawPath(
        trail,
        Paint()
          ..shader = const LinearGradient(
            colors: [Colors.transparent, Color(0xFF8E9AFF)],
          ).createShader(Rect.fromPoints(start, position))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
      _drawRocket(canvas, position, angle, 1);
    }

    if (delivered > 0.01) {
      final center = buttonCenter;
      canvas.drawCircle(
        center,
        39 + delivered * 3,
        Paint()..color = const Color(0xFF72F5C3),
      );
      final check = Path()
        ..moveTo(center.dx - 16, center.dy)
        ..lineTo(center.dx - 5, center.dy + 11)
        ..lineTo(center.dx + 18, center.dy - 14);
      final metric = check.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * delivered.clamp(0, 1)),
        Paint()
          ..color = const Color(0xFF07130F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawCircle(
        center,
        52 + delivered * 24,
        Paint()
          ..color = const Color(
            0xFF72F5C3,
          ).withValues(alpha: (0.2 * (1 - delivered.clamp(0, 1))).clamp(0, 1))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _drawRocket(Canvas canvas, Offset center, double angle, double opacity) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final paint = Paint()..color = Colors.white.withValues(alpha: opacity);
    final body = Path()
      ..moveTo(22, 0)
      ..quadraticBezierTo(7, -11, -12, -8)
      ..lineTo(-18, 0)
      ..lineTo(-12, 8)
      ..quadraticBezierTo(7, 11, 22, 0)
      ..close();
    canvas.drawPath(body, paint);
    canvas.drawPath(
      Path()
        ..moveTo(-7, -8)
        ..lineTo(-16, -18)
        ..lineTo(3, -8)
        ..close(),
      Paint()..color = const Color(0xFFCBD0FF).withValues(alpha: opacity),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-7, 8)
        ..lineTo(-16, 18)
        ..lineTo(3, 8)
        ..close(),
      Paint()..color = const Color(0xFFCBD0FF).withValues(alpha: opacity),
    );
    canvas.drawCircle(
      const Offset(7, 0),
      4,
      Paint()..color = const Color(0xFF6977FF).withValues(alpha: opacity),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RocketButtonPainter oldDelegate) =>
      progress != oldDelegate.progress;
}

class _StarFieldPainter extends CustomPainter {
  const _StarFieldPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var i = 0; i < 48; i++) {
      final x = ((i * 83.0 + 17) % 389) / 389 * size.width;
      final baseY = ((i * 137.0 + 31) % 811) / 811 * size.height;
      final y =
          (baseY + progress * size.height * (0.035 + i % 4 * 0.012)) %
          size.height;
      final twinkle =
          0.22 + 0.28 * math.sin(progress * math.pi * 2 + i * 1.7).abs();
      paint.color = Colors.white.withValues(alpha: twinkle);
      canvas.drawCircle(Offset(x, y), i % 9 == 0 ? 1.6 : 0.8, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarFieldPainter oldDelegate) => true;
}
