import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const HoldToConfirmButtonApp());

class HoldToConfirmButtonApp extends StatelessWidget {
  const HoldToConfirmButtonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF110D05),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const HoldToConfirmButtonDemo(),
    );
  }
}

class HoldToConfirmButtonDemo extends StatefulWidget {
  const HoldToConfirmButtonDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<HoldToConfirmButtonDemo> createState() =>
      _HoldToConfirmButtonDemoState();
}

class _HoldToConfirmButtonDemoState extends State<HoldToConfirmButtonDemo>
    with TickerProviderStateMixin {
  late final AnimationController _hold;
  late final AnimationController _celebration;
  late final AnimationController _ambient;
  Timer? _autoTimer;
  Timer? _resetTimer;
  bool _pressed = false;
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _hold =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1350),
          )
          ..addListener(() => setState(() {}))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && !_confirmed) {
              _complete();
            }
          });
    _celebration = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..addListener(() => setState(() {}));
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..repeat(reverse: true);
    if (widget.autoPlay) {
      _autoTimer = Timer(const Duration(milliseconds: 1200), _startAutoHold);
    }
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _resetTimer?.cancel();
    _hold.dispose();
    _celebration.dispose();
    _ambient.dispose();
    super.dispose();
  }

  void _startAutoHold() {
    if (!mounted || _confirmed || _hold.isAnimating) return;
    _startHold();
  }

  void _startHold() {
    if (_confirmed) return;
    _autoTimer?.cancel();
    _resetTimer?.cancel();
    setState(() => _pressed = true);
    _hold.forward();
  }

  void _releaseHold() {
    if (_confirmed) return;
    setState(() => _pressed = false);
    _hold.animateBack(
      0,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
    if (widget.autoPlay) {
      _autoTimer = Timer(const Duration(milliseconds: 1800), _startAutoHold);
    }
  }

  void _complete() {
    setState(() {
      _pressed = false;
      _confirmed = true;
    });
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!reduceMotion) _celebration.forward(from: 0);
    _resetTimer = Timer(const Duration(milliseconds: 1900), _reset);
  }

  void _reset() {
    if (!mounted) return;
    _hold.value = 0;
    _celebration.value = 0;
    setState(() {
      _pressed = false;
      _confirmed = false;
    });
    if (widget.autoPlay) {
      _autoTimer = Timer(const Duration(milliseconds: 1400), _startAutoHold);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _hold.value;
    final status = _confirmed
        ? 'CONFIRMED'
        : progress > 0.02
        ? 'KEEP HOLDING'
        : 'HOLD TO CONFIRM';

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, 0.08),
                radius: 1.08,
                colors: [Color(0xFF33250C), Color(0xFF0C0904)],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 44, 24, 32),
              child: Column(
                children: [
                  const Text(
                    'MOTION / 021',
                    style: TextStyle(
                      color: Color(0xFFFFCA58),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.8,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'COMMIT\nWITH INTENT.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      height: 0.88,
                      fontSize: 46,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.6,
                    ),
                  ),
                  const Spacer(),
                  AnimatedBuilder(
                    animation: _ambient,
                    builder: (context, child) => Transform.scale(
                      scale: _pressed
                          ? 0.975
                          : 1 + math.sin(_ambient.value * math.pi) * 0.008,
                      child: child,
                    ),
                    child: Semantics(
                      button: true,
                      enabled: !_confirmed,
                      label: 'Hold to confirm',
                      value: _confirmed
                          ? 'Confirmed'
                          : '${(progress * 100).round()} percent',
                      hint: 'Press and hold until complete',
                      child: GestureDetector(
                        key: const Key('hold-confirm-button'),
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (_) => _startHold(),
                        onTapUp: (_) => _releaseHold(),
                        onTapCancel: _releaseHold,
                        child: CustomPaint(
                          key: const Key('hold-confirm-progress'),
                          size: const Size(330, 250),
                          painter: _HoldConfirmPainter(
                            progress: progress,
                            celebration: _celebration.value,
                            pressed: _pressed,
                            confirmed: _confirmed,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    status,
                    key: const Key('hold-confirm-status'),
                    style: TextStyle(
                      color: _confirmed
                          ? const Color(0xFF85F2B6)
                          : progress > 0
                          ? const Color(0xFFFFCA58)
                          : Colors.white38,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3.1,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'PRESS  ·  HOLD  ·  COMMIT',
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

class _HoldConfirmPainter extends CustomPainter {
  const _HoldConfirmPainter({
    required this.progress,
    required this.celebration,
    required this.pressed,
    required this.confirmed,
  });

  final double progress;
  final double celebration;
  final bool pressed;
  final bool confirmed;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final buttonRect = Rect.fromCenter(center: center, width: 286, height: 94);
    final shape = RRect.fromRectAndRadius(
      buttonRect,
      const Radius.circular(48),
    );

    if (celebration > 0) {
      final travel = Curves.easeOutCubic.transform(celebration);
      final fade = 1 - Curves.easeIn.transform(celebration);
      for (var i = 0; i < 24; i++) {
        final angle = i * math.pi * 2 / 24;
        final distance = 58 + travel * (55 + i % 4 * 15);
        final position = center + Offset.fromDirection(angle, distance);
        final color = i.isEven
            ? const Color(0xFFFFCA58)
            : const Color(0xFF85F2B6);
        canvas.drawCircle(
          position,
          2.5 + i % 3,
          Paint()..color = color.withValues(alpha: fade.clamp(0, 1)),
        );
      }
    }

    canvas.drawShadow(
      Path()..addRRect(shape),
      (confirmed ? const Color(0xFF62E49E) : const Color(0xFFFFB82E))
          .withValues(alpha: 0.4),
      24 + progress * 10,
      false,
    );
    canvas.drawRRect(shape, Paint()..color = const Color(0xFF211A0D));

    canvas.save();
    canvas.clipRRect(shape);
    final fillWidth = buttonRect.width * progress;
    final fillRect = Rect.fromLTWH(
      buttonRect.left,
      buttonRect.top,
      fillWidth,
      buttonRect.height,
    );
    if (progress > 0) {
      canvas.drawRect(
        fillRect,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFFFA928), Color(0xFFFFDB69)],
          ).createShader(buttonRect),
      );
      final glowX = buttonRect.left + fillWidth;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(glowX, center.dy),
          width: 28,
          height: buttonRect.height,
        ),
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.transparent,
              Colors.white.withValues(alpha: 0.58),
              Colors.transparent,
            ],
          ).createShader(buttonRect),
      );
    }
    if (confirmed) {
      canvas.drawRRect(shape, Paint()..color = const Color(0xFF85F2B6));
    }
    canvas.restore();

    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = confirmed
            ? const Color(0xFFC7FFDF)
            : Colors.white.withValues(alpha: 0.25 + progress * 0.35),
    );

    if (confirmed) {
      final check = Path()
        ..moveTo(center.dx - 17, center.dy)
        ..lineTo(center.dx - 5, center.dy + 12)
        ..lineTo(center.dx + 20, center.dy - 15);
      canvas.drawPath(
        check,
        Paint()
          ..color = const Color(0xFF082016)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    } else {
      final iconCenter = Offset(buttonRect.left + 46, center.dy);
      canvas.drawCircle(
        iconCenter,
        28,
        Paint()
          ..color = Color.lerp(
            const Color(0xFFFFCA58),
            Colors.white,
            progress * 0.35,
          )!,
      );
      _drawFingerprint(canvas, iconCenter, progress);

      final label = progress < 0.08 ? 'HOLD' : '${(progress * 100).round()}%';
      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: progress > 0.62 ? const Color(0xFF241604) : Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(
          center.dx - textPainter.width / 2 + 22,
          center.dy - textPainter.height / 2,
        ),
      );
    }
  }

  void _drawFingerprint(Canvas canvas, Offset center, double progress) {
    final paint = Paint()
      ..color = const Color(0xFF271A05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final radius = 6.0 + i * 4;
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawArc(
        rect,
        math.pi * (0.12 + i * 0.06),
        math.pi * (1.42 - i * 0.08),
        false,
        paint
          ..color = const Color(
            0xFF271A05,
          ).withValues(alpha: 0.6 + progress * 0.4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HoldConfirmPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      celebration != oldDelegate.celebration ||
      pressed != oldDelegate.pressed ||
      confirmed != oldDelegate.confirmed;
}
