import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

void main() {
  runApp(const GooeyFabMenuApp());
}

class GooeyFabMenuApp extends StatelessWidget {
  const GooeyFabMenuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gooey FAB Menu',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090A0E),
        fontFamily: '.AppleSystemUIFont',
      ),
      home: const GooeyFabMenuDemo(),
    );
  }
}

class GooeyFabMenuDemo extends StatefulWidget {
  const GooeyFabMenuDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<GooeyFabMenuDemo> createState() => _GooeyFabMenuDemoState();
}

class _GooeyFabMenuDemoState extends State<GooeyFabMenuDemo>
    with TickerProviderStateMixin {
  late final AnimationController _controller;

  // Staggered animations to create organic wave motion (liquid flow propagation)
  late final Animation<double> _anim1;
  late final Animation<double> _anim2;
  late final Animation<double> _anim3;

  late final Ticker _particleTicker;

  Timer? _loopTimer;
  bool _expanded = false;
  bool _manualOverride = false;

  // Active liquid snap particles
  final List<LiquidParticle> _particles = [];

  // Track snap states to trigger particle explosions exactly at the threshold
  bool _lastSnapped01 = false;
  bool _lastSnapped12 = false;
  bool _lastSnapped23 = false;

  // Center constants
  static const double _xBase = 90.0;
  static const double _yBase = 452.0;

  // Dynamic spacing offsets
  static const double _offset1 = 88.0;
  static const double _offset2 = 168.0;
  static const double _offset3 = 248.0;

  // Snap distance thresholds
  static const double _snapDist01 = 76.0;
  static const double _snapDist12 = 68.0;
  static const double _snapDist23 = 68.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    );

    // Staggered timelines: Bubble 1 leads on open, collapses last on close
    _anim1 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.70, curve: Curves.easeOutBack),
        reverseCurve: const Interval(0.30, 1.0, curve: Curves.easeInBack),
      ),
    );

    _anim2 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.15, 0.85, curve: Curves.easeOutBack),
        reverseCurve: const Interval(0.15, 0.85, curve: Curves.easeInBack),
      ),
    );

    _anim3 = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.30, 1.0, curve: Curves.easeOutBack),
        reverseCurve: const Interval(0.0, 0.70, curve: Curves.easeInBack),
      ),
    );

    // Physics ticker to update snap particles smoothly at maximum device refresh rate
    _particleTicker = createTicker((elapsed) {
      if (_particles.isNotEmpty) {
        setState(() {
          _updateParticles();
        });
      }
    });
    _particleTicker.start();

    _controller.addListener(_checkSnapThresholds);

    if (widget.autoPlay) {
      _scheduleLoop(const Duration(milliseconds: 1200));
    }
  }

  void _checkSnapThresholds() {
    final y1 = _yBase - _anim1.value * _offset1;
    final y2 = _yBase - _anim2.value * _offset2;
    final y3 = _yBase - _anim3.value * _offset3;

    final d01 = _yBase - y1;
    final d12 = y1 - y2;
    final d23 = y2 - y3;

    final isSnapped01 = d01 >= _snapDist01;
    final isSnapped12 = d12 >= _snapDist12;
    final isSnapped23 = d23 >= _snapDist23;

    // Trigger vector liquid snaps/splashes
    if (isSnapped01 != _lastSnapped01) {
      _spawnParticles(Offset(_xBase, (_yBase + y1) / 2), isSnapped01 ? 10 : 5);
      _lastSnapped01 = isSnapped01;
    }
    if (isSnapped12 != _lastSnapped12) {
      _spawnParticles(Offset(_xBase, (y1 + y2) / 2), isSnapped12 ? 10 : 5);
      _lastSnapped12 = isSnapped12;
    }
    if (isSnapped23 != _lastSnapped23) {
      _spawnParticles(Offset(_xBase, (y2 + y3) / 2), isSnapped23 ? 10 : 5);
      _lastSnapped23 = isSnapped23;
    }
  }

  void _spawnParticles(Offset center, int count) {
    final rand = math.Random();
    for (int i = 0; i < count; i++) {
      // Horizontal burst projection with gravity
      final angle =
          (rand.nextBool() ? 0.0 : math.pi) + (rand.nextDouble() - 0.5) * 0.5;
      final speed = 1.8 + rand.nextDouble() * 3.6;
      final velocity = Offset(
        math.cos(angle) * speed,
        math.sin(angle) * speed - 1.0,
      );

      _particles.add(
        LiquidParticle(
          position: center,
          velocity: velocity,
          size: 2.5 + rand.nextDouble() * 3.5,
          life: 1.0,
          color: const Color(0xFFC5A880),
        ),
      );
    }
  }

  void _updateParticles() {
    final toRemove = <LiquidParticle>[];
    for (final p in _particles) {
      p.update();
      if (p.life <= 0) {
        toRemove.add(p);
      }
    }
    _particles.removeWhere(toRemove.contains);
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    _particleTicker.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _scheduleLoop(Duration delay) {
    _loopTimer?.cancel();
    if (!mounted || _manualOverride || !widget.autoPlay) return;
    _loopTimer = Timer(delay, _runLoop);
  }

  Future<void> _runLoop() async {
    if (!mounted || _manualOverride) return;

    setState(() => _expanded = !_expanded);
    if (_expanded) {
      await _controller.forward();
      _scheduleLoop(const Duration(milliseconds: 3200));
    } else {
      await _controller.reverse();
      _scheduleLoop(const Duration(milliseconds: 2200));
    }
  }

  void _toggleMenu() {
    _loopTimer?.cancel();
    _manualOverride = true;
    setState(() => _expanded = !_expanded);

    if (_expanded) {
      _controller.forward().then((_) => _resumeLoopAfterDelay());
    } else {
      _controller.reverse().then((_) => _resumeLoopAfterDelay());
    }
  }

  void _resumeLoopAfterDelay() {
    if (widget.autoPlay) {
      _loopTimer = Timer(const Duration(milliseconds: 4000), () {
        if (mounted) {
          _manualOverride = false;
          _scheduleLoop(Duration.zero);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background layout with studio lighting
          const Positioned.fill(child: _BackgroundStage()),

          // Ambient grid/mock interface behind FAB
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                // Dim background slightly as menu opens
                final dimVal = (_anim1.value + _anim2.value + _anim3.value) / 3;
                return Opacity(
                  opacity: (1.0 - (dimVal * 0.28)).clamp(0.0, 1.0),
                  child: const _MockFeedContent(),
                );
              },
            ),
          ),

          // Interactive FAB Menu overlay
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 480,
              width: 180,
              margin: const EdgeInsets.only(bottom: 24),
              child: Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  // Layer 1: Mathematically Perfect Vector Custom Gooey Bridges & Circles
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: _GooeyMenuPainter(
                            anim1: _anim1.value,
                            anim2: _anim2.value,
                            anim3: _anim3.value,
                            particles: _particles,
                          ),
                        );
                      },
                    ),
                  ),

                  // Layer 2: Sharp Icons & Labels aligned on top of the CustomPaint centers
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        final y1 = _yBase - _anim1.value * _offset1;
                        final y2 = _yBase - _anim2.value * _offset2;
                        final y3 = _yBase - _anim3.value * _offset3;

                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // Option 1: CAMERA
                            Positioned(
                              top: y1 - 23.0,
                              left: _xBase - 23.0,
                              child: _MenuIconItem(
                                icon: Icons.camera_alt_rounded,
                                opacity: _anim1.value,
                                scale: _anim1.value,
                                label: 'CAMERA',
                                labelOffsetX: -78.0,
                              ),
                            ),

                            // Option 2: VIDEO
                            Positioned(
                              top: y2 - 23.0,
                              left: _xBase - 23.0,
                              child: _MenuIconItem(
                                icon: Icons.videocam_rounded,
                                opacity: _anim2.value,
                                scale: _anim2.value,
                                label: 'VIDEO',
                                labelOffsetX: -68.0,
                              ),
                            ),

                            // Option 3: AUDIO
                            Positioned(
                              top: y3 - 23.0,
                              left: _xBase - 23.0,
                              child: _MenuIconItem(
                                icon: Icons.mic_rounded,
                                opacity: _anim3.value,
                                scale: _anim3.value,
                                label: 'AUDIO',
                                labelOffsetX: -68.0,
                              ),
                            ),

                            // Base FAB Button Trigger
                            Positioned(
                              top: _yBase - 28.0,
                              left: _xBase - 28.0,
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.transparent,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    width: 1.0,
                                  ),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: _toggleMenu,
                                    borderRadius: BorderRadius.circular(28),
                                    child: Center(
                                      child: Transform.rotate(
                                        angle: _anim1.value * (math.pi / 4) * 3,
                                        child: Icon(
                                          Icons.add_rounded,
                                          color:
                                              Color.lerp(
                                                Colors.black,
                                                Colors.white,
                                                _anim1.value,
                                              ) ??
                                              Colors.white,
                                          size: 28,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Header title and Mode indicators
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'GOOEY FAB MENU',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 4.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          widget.autoPlay
                              ? Icons.loop_rounded
                              : Icons.gesture_rounded,
                          color: const Color(0xFFC5A880),
                          size: 11,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.autoPlay
                              ? (_manualOverride
                                    ? 'MANUAL (PAUSED)'
                                    : 'PREVIEW MODE (LOOPING)')
                              : 'INTERACTIVE MODE',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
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

/// Dynamic studio background stage
class _BackgroundStage extends StatelessWidget {
  const _BackgroundStage();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.3,
          colors: [
            Color(0xFF14151C), // Deep charcoal blue center
            Color(0xFF08090C), // Slate black edge
          ],
        ),
      ),
    );
  }
}

/// A Mock feed panel behind the Floating Action Menu (completely clean header area)
class _MockFeedContent extends StatelessWidget {
  const _MockFeedContent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 86),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pushed spacing down to leave the title area entirely clean
          const SizedBox(height: 20),
          Expanded(
            child: ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              separatorBuilder: (context, index) => const SizedBox(height: 18),
              itemBuilder: (context, index) {
                return Container(
                  height: 90,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white.withValues(alpha: 0.02),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.04),
                      width: 1.0,
                    ),
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white.withValues(alpha: 0.04),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 120,
                              height: 12,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                color: Colors.white.withValues(alpha: 0.06),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 190,
                              height: 8,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                                color: Colors.white.withValues(alpha: 0.03),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom Painter that draws anti-aliased mathematical vector metaballs
class _GooeyMenuPainter extends CustomPainter {
  final double anim1;
  final double anim2;
  final double anim3;
  final List<LiquidParticle> particles;

  _GooeyMenuPainter({
    required this.anim1,
    required this.anim2,
    required this.anim3,
    required this.particles,
  });

  // Centers
  static const double xBase = _GooeyFabMenuDemoState._xBase;
  static const double yBase = _GooeyFabMenuDemoState._yBase;

  // Spacing offsets
  static const double offset1 = _GooeyFabMenuDemoState._offset1;
  static const double offset2 = _GooeyFabMenuDemoState._offset2;
  static const double offset3 = _GooeyFabMenuDemoState._offset3;

  // Snap thresholds
  static const double snapDist01 = _GooeyFabMenuDemoState._snapDist01;
  static const double snapDist12 = _GooeyFabMenuDemoState._snapDist12;
  static const double snapDist23 = _GooeyFabMenuDemoState._snapDist23;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color =
          const Color(0xFFC5A880) // Champagne Gold
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final y1 = yBase - anim1 * offset1;
    final y2 = yBase - anim2 * offset2;
    final y3 = yBase - anim3 * offset3;

    final cBase = const Offset(xBase, yBase);
    final c1 = Offset(xBase, y1);
    final c2 = Offset(xBase, y2);
    final c3 = Offset(xBase, y3);

    const double rBase = 28.0;
    const double rChild = 23.0;

    // 1. Draw gooey connecting bridges (only if within snap thresholds)
    _drawGooeyBridge(canvas, cBase, rBase, c1, rChild, snapDist01, paint);
    _drawGooeyBridge(canvas, c1, rChild, c2, rChild, snapDist12, paint);
    _drawGooeyBridge(canvas, c2, rChild, c3, rChild, snapDist23, paint);

    // 2. Draw sharp, anti-aliased vector menu circles
    canvas.drawCircle(cBase, rBase, paint);
    if (anim1 > 0.01) {
      canvas.drawCircle(c1, rChild * anim1.clamp(0.0, 1.0), paint);
    }
    if (anim2 > 0.01) {
      canvas.drawCircle(c2, rChild * anim2.clamp(0.0, 1.0), paint);
    }
    if (anim3 > 0.01) {
      canvas.drawCircle(c3, rChild * anim3.clamp(0.0, 1.0), paint);
    }

    // 3. Draw active vector snap/splash particles
    final particlePaint = Paint()..style = PaintingStyle.fill;
    for (final p in particles) {
      canvas.drawCircle(
        p.position,
        p.size,
        particlePaint
          ..color = p.color.withValues(alpha: p.life.clamp(0.0, 1.0)),
      );
    }
  }

  /// Calculates dynamic bezier bridge path between two circles
  void _drawGooeyBridge(
    Canvas canvas,
    Offset c1,
    double r1,
    Offset c2,
    double r2,
    double snapDist,
    Paint paint,
  ) {
    final d = (c2 - c1).distance;
    if (d >= snapDist || d <= 0) return;

    final u = (c2 - c1) / d; // direction vector
    final v = Offset(-u.dy, u.dx); // normal vector

    // Stretch ratio: 0.0 (overlapping) -> 1.0 (fully snapped)
    final stretchRatio = (d / snapDist).clamp(0.0, 1.0);

    // The attachment angle narrows as stretch increases
    final angle = math.max(0.14, (math.pi / 2.2) * (1.0 - stretchRatio));

    // Tangent points on circle 1
    final p1l = c1 + v * r1 * math.cos(angle) + u * r1 * math.sin(angle);
    final p1r = c1 - v * r1 * math.cos(angle) + u * r1 * math.sin(angle);

    // Tangent points on circle 2
    final p2l = c2 + v * r2 * math.cos(angle) - u * r2 * math.sin(angle);
    final p2r = c2 - v * r2 * math.cos(angle) - u * r2 * math.sin(angle);

    // Midpoint
    final mid = (c1 + c2) / 2;

    // Pinch thickness shrinks dynamically towards stretch threshold
    final pinchWidth = math.max(1.8, (r2 * 0.9) * (1.0 - stretchRatio));
    final ml = mid + v * pinchWidth;
    final mr = mid - v * pinchWidth;

    // Draw perfectly clean, vector-sharp bridge
    final path = Path()
      ..moveTo(p1l.dx, p1l.dy)
      ..quadraticBezierTo(ml.dx, ml.dy, p2l.dx, p2l.dy)
      ..lineTo(p2r.dx, p2r.dy)
      ..quadraticBezierTo(mr.dx, mr.dy, p1r.dx, p1r.dy)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GooeyMenuPainter oldDelegate) {
    return oldDelegate.anim1 != anim1 ||
        oldDelegate.anim2 != anim2 ||
        oldDelegate.anim3 != anim3 ||
        oldDelegate.particles.length != particles.length ||
        particles.isNotEmpty;
  }
}

/// Menu sub-items featuring crisp icons and clean fly-out labels
class _MenuIconItem extends StatelessWidget {
  const _MenuIconItem({
    required this.icon,
    required this.opacity,
    required this.scale,
    required this.label,
    required this.labelOffsetX,
  });

  final IconData icon;
  final double opacity;
  final double scale;
  final String label;
  final double labelOffsetX;

  @override
  Widget build(BuildContext context) {
    // Stagger item scale to pop open after expanding
    final curvedScale = Curves.easeOutBack.transform(scale.clamp(0.0, 1.0));

    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: Transform.scale(
        scale: curvedScale,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Rounded background placeholder for tap feedback
            const SizedBox(width: 46, height: 46),

            // Floating text label (shifted horizontally)
            Positioned(
              left: labelOffsetX,
              child: Opacity(
                opacity: ((opacity - 0.4).clamp(0.0, 1.0) / 0.6).clamp(
                  0.0,
                  1.0,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14151C),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                      width: 1.0,
                    ),
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.0,
                    ),
                  ),
                ),
              ),
            ),

            // Icon centered on top of gooey bubble
            Icon(icon, color: Colors.black, size: 21),
          ],
        ),
      ),
    );
  }
}

/// Particle model representing liquid droplets ejected on bridge snap
class LiquidParticle {
  Offset position;
  Offset velocity;
  double size;
  double life; // 1.0 (spawned) -> 0.0 (faded out)
  final Color color;

  LiquidParticle({
    required this.position,
    required this.velocity,
    required this.size,
    required this.life,
    required this.color,
  });

  void update() {
    position += velocity;
    // Air friction & mild gravity
    velocity = Offset(velocity.dx * 0.94, velocity.dy * 0.94 + 0.16);
    life -= 0.035;
  }
}
