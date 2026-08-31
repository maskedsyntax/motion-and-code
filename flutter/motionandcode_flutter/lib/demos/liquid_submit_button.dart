import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const LiquidSubmitButtonApp());

class LiquidSubmitButtonApp extends StatelessWidget {
  const LiquidSubmitButtonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF07110E),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const LiquidSubmitButtonDemo(),
    );
  }
}

class LiquidSubmitButtonDemo extends StatefulWidget {
  const LiquidSubmitButtonDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<LiquidSubmitButtonDemo> createState() => _LiquidSubmitButtonDemoState();
}

class _LiquidSubmitButtonDemoState extends State<LiquidSubmitButtonDemo>
    with TickerProviderStateMixin {
  late final AnimationController _progress;
  late final AnimationController _ambient;
  Timer? _autoTimer;
  Timer? _resetTimer;

  bool get _running => _progress.isAnimating;
  bool get _complete => _progress.value >= 0.995;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..addListener(() => setState(() {}));
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
    if (widget.autoPlay) {
      _autoTimer = Timer(const Duration(milliseconds: 1100), _submit);
    }
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _resetTimer?.cancel();
    _progress.dispose();
    _ambient.dispose();
    super.dispose();
  }

  void _submit() {
    if (!mounted || _running) return;
    _autoTimer?.cancel();
    _resetTimer?.cancel();

    if (_complete) {
      _progress.value = 0;
      setState(() {});
    }

    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _progress.value = 1;
      setState(() {});
      _scheduleReset();
      return;
    }

    _progress.forward(from: 0).whenComplete(_scheduleReset);
  }

  void _scheduleReset() {
    if (!mounted) return;
    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      _progress.value = 0;
      setState(() {});
      if (widget.autoPlay) {
        _autoTimer = Timer(const Duration(milliseconds: 1600), _submit);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = _progress.value;
    final fill = Curves.easeInOutCubic.transform(
      const Interval(0.16, 0.72).transform(p),
    );
    final success = Curves.easeOutBack.transform(
      const Interval(0.72, 1).transform(p),
    );
    final status = p < 0.08
        ? 'READY'
        : p < 0.72
        ? 'SENDING'
        : 'SENT';

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF10231C), Color(0xFF050A08)],
              ),
            ),
          ),
          Positioned(
            top: -130,
            right: -120,
            child: _GlowOrb(
              size: 390,
              color: const Color(0xFF35F2A1).withValues(alpha: 0.11),
            ),
          ),
          Positioned(
            bottom: -170,
            left: -120,
            child: _GlowOrb(
              size: 420,
              color: const Color(0xFF00A875).withValues(alpha: 0.09),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 44, 26, 34),
              child: Column(
                children: [
                  const Text(
                    'MOTION / 017',
                    style: TextStyle(
                      color: Color(0xFF67E8B3),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.8,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'MAKE IT\nFLOW.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      height: 0.88,
                      fontSize: 49,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.8,
                    ),
                  ),
                  const Spacer(),
                  AnimatedBuilder(
                    animation: _ambient,
                    builder: (context, child) {
                      final breathe = math.sin(_ambient.value * math.pi * 2);
                      return Transform.translate(
                        offset: Offset(0, p == 0 ? breathe * 3 : 0),
                        child: child,
                      );
                    },
                    child: Semantics(
                      button: true,
                      enabled: !_running,
                      label: 'Submit form',
                      value: status,
                      child: GestureDetector(
                        key: const Key('liquid-submit-button'),
                        onTap: _submit,
                        child: SizedBox(
                          width: 286,
                          height: 112,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                key: const Key('liquid-submit-progress'),
                                size: const Size(286, 112),
                                painter: _LiquidButtonPainter(
                                  progress: p,
                                  fill: fill,
                                  success: success,
                                  wavePhase: _ambient.value,
                                ),
                              ),
                              Opacity(
                                opacity:
                                    (1 -
                                            const Interval(
                                              0.05,
                                              0.23,
                                            ).transform(p))
                                        .clamp(0, 1),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'SUBMIT',
                                      style: TextStyle(
                                        color: Color(0xFF05110C),
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 2.4,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Icon(
                                      Icons.arrow_upward_rounded,
                                      color: Color(0xFF05110C),
                                      size: 21,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 35),
                  Text(
                    status,
                    key: const Key('liquid-submit-status'),
                    style: TextStyle(
                      color: p >= 0.72
                          ? const Color(0xFF62F4B6)
                          : Colors.white54,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3.4,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'TAP TO SEND  ·  NO SPLASHES',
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

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }
}

class _LiquidButtonPainter extends CustomPainter {
  const _LiquidButtonPainter({
    required this.progress,
    required this.fill,
    required this.success,
    required this.wavePhase,
  });

  final double progress;
  final double fill;
  final double success;
  final double wavePhase;

  @override
  void paint(Canvas canvas, Size size) {
    final morph = Curves.easeInOutCubic.transform(
      const Interval(0.02, 0.24).transform(progress),
    );
    final expand = Curves.easeOutBack.transform(
      const Interval(0.7, 0.93).transform(progress),
    );
    final width = _lerp(size.width, size.height, morph) + expand * 8;
    final height = size.height - morph * 8 + expand * 8;
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: width,
      height: height,
    );
    final radius = Radius.circular(height / 2);
    final shape = RRect.fromRectAndRadius(rect, radius);

    canvas.drawShadow(
      Path()..addRRect(shape),
      const Color(0xFF2CF09D).withValues(alpha: 0.42),
      22 + success * 12,
      false,
    );
    canvas.drawRRect(shape, Paint()..color = const Color(0xFFB8FFDC));

    canvas.save();
    canvas.clipRRect(shape);
    if (progress > 0.03) {
      final liquidTop = rect.bottom - rect.height * fill;
      final wave = Path()..moveTo(rect.left - 20, liquidTop);
      for (double x = rect.left - 20; x <= rect.right + 20; x += 4) {
        final y =
            liquidTop +
            math.sin((x / 19) + wavePhase * math.pi * 2) *
                (4.5 * (1 - success));
        wave.lineTo(x, y);
      }
      wave
        ..lineTo(rect.right + 20, rect.bottom + 10)
        ..lineTo(rect.left - 20, rect.bottom + 10)
        ..close();
      canvas.drawPath(wave, Paint()..color = const Color(0xFF19D98C));

      final bubblePaint = Paint()..color = Colors.white.withValues(alpha: 0.45);
      for (var i = 0; i < 5; i++) {
        final lane = i / 4;
        final travel = (fill * 1.4 + i * 0.17) % 1;
        final x = rect.left + 25 + lane * (rect.width - 50);
        final y = rect.bottom - travel * rect.height * 0.92;
        canvas.drawCircle(Offset(x, y), 2.3 + (i % 2) * 1.2, bubblePaint);
      }
    }
    canvas.restore();

    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.38),
    );

    if (success > 0.01) {
      final center = rect.center;
      final check = Path()
        ..moveTo(center.dx - 18, center.dy)
        ..lineTo(center.dx - 5, center.dy + 13)
        ..lineTo(center.dx + 21, center.dy - 15);
      final metric = check.computeMetrics().first;
      final drawn = metric.extractPath(0, metric.length * success.clamp(0, 1));
      canvas.drawPath(
        drawn,
        Paint()
          ..color = const Color(0xFF04110B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  bool shouldRepaint(covariant _LiquidButtonPainter oldDelegate) =>
      progress != oldDelegate.progress || wavePhase != oldDelegate.wavePhase;
}
