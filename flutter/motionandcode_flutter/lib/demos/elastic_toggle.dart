import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const ElasticToggleApp());

class ElasticToggleApp extends StatelessWidget {
  const ElasticToggleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF070907),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const ElasticToggleDemo(),
    );
  }
}

class ElasticToggleDemo extends StatefulWidget {
  const ElasticToggleDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<ElasticToggleDemo> createState() => _ElasticToggleDemoState();
}

class _ElasticToggleDemoState extends State<ElasticToggleDemo>
    with TickerProviderStateMixin {
  late final AnimationController _position;
  late final AnimationController _ripple;
  late final AnimationController _breath;
  Timer? _autoTimer;
  Timer? _resumeTimer;
  bool _enabled = false;
  bool _dragging = false;
  double _stretch = 0;
  double _dragStartPosition = 0;

  @override
  void initState() {
    super.initState();
    _position = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..addListener(() => setState(() {}));
    _ripple = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..addListener(() => setState(() {}));
    _breath =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1700),
          )
          ..repeat(reverse: true)
          ..addListener(() => setState(() {}));
    if (widget.autoPlay) _scheduleAuto(const Duration(milliseconds: 1300));
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _resumeTimer?.cancel();
    _position.dispose();
    _ripple.dispose();
    _breath.dispose();
    super.dispose();
  }

  void _scheduleAuto(Duration delay) {
    _autoTimer?.cancel();
    _autoTimer = Timer(delay, () {
      if (!mounted || !widget.autoPlay || _dragging) return;
      _settle(!_enabled, manual: false);
      _scheduleAuto(const Duration(seconds: 3));
    });
  }

  void _pauseAuto() {
    _autoTimer?.cancel();
    _resumeTimer?.cancel();
    if (widget.autoPlay) {
      _resumeTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) _scheduleAuto(Duration.zero);
      });
    }
  }

  void _settle(bool enabled, {bool manual = true}) {
    if (manual) _pauseAuto();
    setState(() {
      _enabled = enabled;
      _dragging = false;
      _stretch = 0;
    });
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _position.value = enabled ? 1 : 0;
    } else {
      _position.animateTo(
        enabled ? 1 : 0,
        duration: const Duration(milliseconds: 620),
        curve: Curves.elasticOut,
      );
      _ripple.forward(from: 0);
    }
  }

  void _onDragStart(DragStartDetails details) {
    _pauseAuto();
    _position.stop();
    setState(() {
      _dragging = true;
      _dragStartPosition = _position.value;
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _position.value = (_position.value + details.delta.dx / 154).clamp(0, 1);
      final movement = (_position.value - _dragStartPosition).abs();
      _stretch = math.sin(math.min(1, movement * 2.2) * math.pi / 2);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dx;
    final target = velocity.abs() > 250 ? velocity > 0 : _position.value >= 0.5;
    _settle(target);
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = const Color(0xFFB9FF54);
    final p = _position.value;
    final background = Color.lerp(
      const Color(0xFF090B09),
      const Color(0xFF121A0B),
      p,
    )!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            color: background,
          ),
          Positioned(
            top: -170,
            left: -120,
            child: Container(
              width: 430,
              height: 430,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    activeColor.withValues(alpha: 0.04 + p * 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 42,
                ),
                child: Column(
                  children: [
                    const Text(
                      'FOCUS / SIGNAL',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'STRETCH\nTHE STATE.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        height: 0.9,
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2,
                      ),
                    ),
                    const Spacer(),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        if (!reduceMotion)
                          Transform.scale(
                            scale: 1 + _ripple.value * 0.85,
                            child: Opacity(
                              opacity: (1 - _ripple.value) * p,
                              child: Container(
                                width: 226,
                                height: 118,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(70),
                                  border: Border.all(
                                    color: activeColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Semantics(
                          button: true,
                          toggled: _enabled,
                          excludeSemantics: true,
                          label: 'Focus signal',
                          value: _enabled ? 'On' : 'Off',
                          hint: 'Tap or drag to toggle',
                          child: GestureDetector(
                            key: const Key('elastic-toggle-control'),
                            onTap: () => _settle(!_enabled),
                            onHorizontalDragStart: _onDragStart,
                            onHorizontalDragUpdate: _onDragUpdate,
                            onHorizontalDragEnd: _onDragEnd,
                            child: CustomPaint(
                              key: const Key('elastic-toggle-painter'),
                              size: const Size(226, 118),
                              painter: _ElasticTogglePainter(
                                progress: p,
                                stretch: reduceMotion ? 0 : _stretch,
                                pressed: _dragging,
                                pulse: _breath.value,
                                activeColor: activeColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 42),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: Column(
                        key: ValueKey(_enabled),
                        children: [
                          Text(
                            _enabled ? 'SIGNAL ON' : 'SIGNAL OFF',
                            key: const Key('elastic-toggle-status'),
                            style: TextStyle(
                              color: _enabled ? activeColor : Colors.white70,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _enabled
                                ? 'Distractions are being filtered.'
                                : 'Everything is allowed through.',
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'TAP OR DRAG',
                      style: TextStyle(
                        color: Colors.white30,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ElasticTogglePainter extends CustomPainter {
  const _ElasticTogglePainter({
    required this.progress,
    required this.stretch,
    required this.pressed,
    required this.pulse,
    required this.activeColor,
  });

  final double progress;
  final double stretch;
  final bool pressed;
  final double pulse;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final track = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    final trackColor = Color.lerp(
      const Color(0xFF23262A),
      const Color(0xFF263719),
      progress,
    )!;
    canvas.drawRRect(track, Paint()..color = trackColor);
    canvas.drawRRect(
      track.deflate(1),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.13)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final radius = 43.0;
    final startX = radius + 15;
    final endX = size.width - radius - 15;
    final centerX = startX + (endX - startX) * progress;
    final direction = progress >= 0.5 ? 1.0 : -1.0;
    final extra = stretch * 25;
    final halfWidth = radius + extra;
    final squeeze = pressed ? 0.91 : 1.0;
    final center = Offset(centerX, size.height / 2);

    if (stretch > 0.02) {
      final anchorX = direction > 0 ? startX : endX;
      final bridge = Path()
        ..moveTo(anchorX, center.dy - radius * 0.58)
        ..cubicTo(
          anchorX + direction * extra * 0.9,
          center.dy - radius,
          center.dx - direction * halfWidth,
          center.dy - radius * squeeze,
          center.dx,
          center.dy - radius * squeeze,
        )
        ..lineTo(center.dx, center.dy + radius * squeeze)
        ..cubicTo(
          center.dx - direction * halfWidth,
          center.dy + radius * squeeze,
          anchorX + direction * extra * 0.9,
          center.dy + radius,
          anchorX,
          center.dy + radius * 0.58,
        )
        ..close();
      canvas.drawPath(
        bridge,
        Paint()
          ..color = Color.lerp(
            Colors.white,
            activeColor,
            progress,
          )!.withValues(alpha: 0.88),
      );
    }

    final thumbRect = Rect.fromCenter(
      center: center,
      width: halfWidth * 2,
      height: radius * 2 * squeeze,
    );
    final thumbColor = Color.lerp(
      const Color(0xFFF4F5F5),
      activeColor,
      progress,
    )!;
    canvas.drawOval(
      thumbRect,
      Paint()
        ..color = thumbColor
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          4 + progress * (7 + pulse * 2),
        ),
    );
    canvas.drawOval(thumbRect, Paint()..color = thumbColor);

    final iconPaint = Paint()
      ..color = const Color(0xFF11130F)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    if (progress > 0.5) {
      final path = Path()
        ..moveTo(center.dx - 13, center.dy)
        ..lineTo(center.dx - 4, center.dy + 9)
        ..lineTo(center.dx + 14, center.dy - 11);
      canvas.drawPath(path, iconPaint);
    } else {
      canvas.drawLine(
        center.translate(-9, -9),
        center.translate(9, 9),
        iconPaint,
      );
      canvas.drawLine(
        center.translate(9, -9),
        center.translate(-9, 9),
        iconPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ElasticTogglePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.stretch != stretch ||
      oldDelegate.pressed != pressed ||
      oldDelegate.pulse != pulse;
}
