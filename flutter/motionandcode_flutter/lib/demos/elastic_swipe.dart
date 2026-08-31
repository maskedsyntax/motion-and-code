import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

void main() {
  runApp(const ElasticSwipeActionApp());
}

class ElasticSwipeActionApp extends StatelessWidget {
  const ElasticSwipeActionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Elastic Swipe Menu',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090A0E),
        fontFamily: '.AppleSystemUIFont',
      ),
      home: const ElasticSwipeDemo(),
    );
  }
}

class ElasticSwipeDemo extends StatefulWidget {
  const ElasticSwipeDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<ElasticSwipeDemo> createState() => _ElasticSwipeDemoState();
}

class _ElasticSwipeDemoState extends State<ElasticSwipeDemo>
    with TickerProviderStateMixin {
  // List of active tasks
  final List<TaskData> _tasks = [];

  // Main controller for driving autoplay swipe sequence
  late final AnimationController _autoSwipeController;
  late final Ticker _particleTicker;

  Timer? _loopTimer;
  bool _manualOverride = false;

  // Stored active particles for delete explosions
  final List<SwipeParticle> _particles = [];

  // Key configuration thresholds
  static const double _snapThreshold = 158.0;
  static const double _cardHeight = 78.0;
  static const double _cardSpacing = 16.0;

  @override
  void initState() {
    super.initState();
    _resetTasks();

    _autoSwipeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // Physics ticker to update spark particles smoothly
    _particleTicker = createTicker((elapsed) {
      if (_particles.isNotEmpty) {
        setState(() {
          _updateParticles();
        });
      }
    });
    _particleTicker.start();

    _autoSwipeController.addListener(_onAutoSwipeTick);

    if (widget.autoPlay) {
      _scheduleLoop(const Duration(milliseconds: 1200));
    }
  }

  void _resetTasks() {
    _tasks.clear();
    _tasks.addAll([
      TaskData(
        title: 'Render Vector Metaballs',
        category: 'MOTION DESIGN',
        time: '10:30 AM',
      ),
      TaskData(
        title: 'Optimize Bezier Nav Dips',
        category: 'DART GRAPHICS',
        time: '02:15 PM',
      ),
      TaskData(
        title: 'Integrate Elastic Spring Curves',
        category: 'USER EXPERIENCE',
        time: '05:00 PM',
      ),
      TaskData(
        title: 'Audit Performance Telemetry',
        category: 'COMPILER PROFILE',
        time: '07:45 PM',
      ),
    ]);
  }

  void _onAutoSwipeTick() {
    if (_manualOverride || !widget.autoPlay || _tasks.isEmpty) return;

    final progress = _autoSwipeController.value;

    // Autoplay phase 1: Swipe first card with elastic anticipation & pull
    if (progress < 0.65) {
      final t = progress / 0.65; // 0.0 -> 1.0
      final double swipeVal;
      if (t < 0.35) {
        // Soft pull
        final t1 = t / 0.35;
        swipeVal = Curves.easeOutQuad.transform(t1) * 32.0;
      } else if (t < 0.5) {
        // Tension hold
        swipeVal = 32.0;
      } else {
        // Snap-pull with spring curve
        final t2 = (t - 0.5) / 0.5;
        swipeVal =
            32.0 +
            Curves.easeOutBack.transform(t2) * (_snapThreshold - 32.0 + 8.0);
      }
      setState(() {
        _tasks[0].dragX = swipeVal;
      });
    }
    // Autoplay phase 2: Snap! Trigger sparks, slide card offscreen, then collapse gap
    else if (progress >= 0.65 && !_tasks[0].isDeleting) {
      _triggerDeleteSequence(0);
    }
  }

  void _triggerDeleteSequence(int index) {
    if (index >= _tasks.length || _tasks[index].isDeleting) return;

    final task = _tasks[index];
    task.isDeleting = true;

    // Trigger visual particle explosion at center of the deletion action strip
    final cardWidth = 360.0; // constrained list width
    final burstX = cardWidth - (task.dragX / 2);
    final burstY =
        (index * (_cardHeight + _cardSpacing)) +
        (_cardHeight / 2) +
        144.0; // Exact top screen offset

    _spawnDeleteSparks(Offset(burstX, burstY));

    // Phase 1: Slide card offscreen elastically to the left
    final slideOutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );

    final slideAnim = Tween<double>(begin: task.dragX, end: 400.0).animate(
      CurvedAnimation(parent: slideOutController, curve: Curves.fastOutSlowIn),
    );

    slideOutController.addListener(() {
      setState(() {
        task.dragX = slideAnim.value;
      });
    });

    slideOutController.forward().then((_) {
      slideOutController.dispose();

      // Phase 2: Collapse height
      task.heightController.forward().then((_) {
        setState(() {
          _tasks.remove(task);
        });

        if (widget.autoPlay) {
          if (_tasks.isNotEmpty) {
            // Schedule the next card to swipe after a short pause (550ms)
            _loopTimer = Timer(const Duration(milliseconds: 550), () {
              if (mounted && !_manualOverride) {
                _autoSwipeController.forward(from: 0.0);
              }
            });
          } else {
            // Repopulate and restart loop after 2 seconds
            _loopTimer = Timer(const Duration(milliseconds: 2000), () {
              if (mounted && !_manualOverride) {
                setState(() {
                  _resetTasks();
                });
                _autoSwipeController.reset();
                _scheduleLoop(const Duration(milliseconds: 800));
              }
            });
          }
        }
      });
    });
  }

  void _spawnDeleteSparks(Offset center) {
    final rand = math.Random();
    const count = 18;
    for (int i = 0; i < count; i++) {
      // Circular splash explosion
      final angle = rand.nextDouble() * 2.0 * math.pi;
      final speed = 2.0 + rand.nextDouble() * 4.5;
      final velocity = Offset(
        math.cos(angle) * speed,
        math.sin(angle) * speed - 0.8,
      );

      _particles.add(
        SwipeParticle(
          position: center,
          velocity: velocity,
          size: 2.0 + rand.nextDouble() * 4.0,
          life: 1.0,
          color: rand.nextBool()
              ? const Color(0xFFE11D48)
              : const Color(0xFFFDA4AF), // Deep crimson & light pink embers
        ),
      );
    }
  }

  void _updateParticles() {
    final toRemove = <SwipeParticle>[];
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
    _autoSwipeController.dispose();
    for (final t in _tasks) {
      t.dispose();
    }
    super.dispose();
  }

  void _scheduleLoop(Duration delay) {
    _loopTimer?.cancel();
    if (!mounted || _manualOverride || !widget.autoPlay) return;
    _loopTimer = Timer(delay, _runLoop);
  }

  void _runLoop() {
    if (!mounted || _manualOverride) return;
    _autoSwipeController.forward(from: 0.0);
  }

  void _onManualDragUpdate(DragUpdateDetails details, int index) {
    _loopTimer?.cancel();
    _manualOverride = true;

    setState(() {
      final task = _tasks[index];
      final rawDrag = task.dragX - details.delta.dx;
      // Rubber band friction: apply resistance after 80px to feel elastic
      if (rawDrag <= 80.0) {
        task.dragX = rawDrag.clamp(0.0, _snapThreshold + 20.0);
      } else {
        final excess = rawDrag - 80.0;
        task.dragX = (80.0 + excess * 0.48).clamp(0.0, _snapThreshold + 20.0);
      }
    });
  }

  void _onManualDragEnd(DragEndDetails details, int index) {
    if (index >= _tasks.length) return;
    final task = _tasks[index];

    // If dragged past snap threshold, delete immediately
    if (task.dragX >= _snapThreshold) {
      _triggerDeleteSequence(index);
    }
    // Otherwise spring back with landing jiggle
    else {
      final springController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 480),
      );
      final anim = Tween<double>(begin: task.dragX, end: 0.0).animate(
        CurvedAnimation(parent: springController, curve: Curves.easeOutBack),
      );
      springController.addListener(() {
        setState(() {
          task.dragX = anim.value;
        });
      });
      springController.forward().then((_) => springController.dispose());
      _resumeLoopAfterDelay();
    }
  }

  void _resumeLoopAfterDelay() {
    if (widget.autoPlay) {
      _loopTimer = Timer(const Duration(seconds: 5), () {
        if (mounted) {
          _manualOverride = false;
          setState(() {
            _resetTasks();
          });
          _autoSwipeController.reset();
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

          // Main Task List (Constrained centered container to look premium)
          Center(
            child: Container(
              width: 360,
              margin: const EdgeInsets.only(top: 120),
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 24),
                itemCount: _tasks.length,
                itemBuilder: (context, index) {
                  final task = _tasks[index];

                  return AnimatedBuilder(
                    animation: task.heightAnimation,
                    builder: (context, child) {
                      // Smooth height collapse animation on item deletion
                      final heightVal =
                          _cardHeight * (1.0 - task.heightAnimation.value);
                      final marginVal =
                          _cardSpacing * (1.0 - task.heightAnimation.value);

                      return Opacity(
                        opacity: (1.0 - task.heightAnimation.value).clamp(
                          0.0,
                          1.0,
                        ),
                        child: Container(
                          height: heightVal,
                          margin: EdgeInsets.only(bottom: marginVal),
                          child: ClipRect(
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                // Layer 1: Stretchy Rubber Elastic Background (Action Panel)
                                Positioned(
                                  top: 0,
                                  height: _cardHeight,
                                  left: 0,
                                  right: 0,
                                  child: CustomPaint(
                                    painter: _RubberActionPainter(
                                      dragX: task.dragX,
                                      snapThreshold: _snapThreshold,
                                    ),
                                  ),
                                ),

                                // Layer 2: Deletion indicators/icons inside background
                                Positioned(
                                  top: 0,
                                  height: _cardHeight,
                                  left: 0,
                                  right: 0,
                                  child: _ActionForegroundLayer(
                                    dragX: task.dragX,
                                    snapThreshold: _snapThreshold,
                                  ),
                                ),

                                // Layer 3: Interactive sliding card on top
                                Positioned(
                                  top: 0,
                                  height: _cardHeight,
                                  left: -task.dragX, // Slide card leftwards
                                  right: task.dragX,
                                  child: GestureDetector(
                                    onHorizontalDragUpdate: (details) =>
                                        _onManualDragUpdate(details, index),
                                    onHorizontalDragEnd: (details) =>
                                        _onManualDragEnd(details, index),
                                    child: _TaskCard(task: task),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),

          // Layer 4: Global Particle Explosion Overlay
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ParticleOverlayPainter(particles: _particles),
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
                      'ELASTIC SWIPE MENU',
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

/// Custom Painter that draws the stretchy, rubber action background
class _RubberActionPainter extends CustomPainter {
  final double dragX;
  final double snapThreshold;

  _RubberActionPainter({required this.dragX, required this.snapThreshold});

  @override
  void paint(Canvas canvas, Size size) {
    if (dragX <= 1.0) return;

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFE11D48), // Bright Crimson
          Color(0xFF9F1239), // Deep Rose
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(size.width - dragX, 0, dragX, size.height))
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final w = size.width;
    final h = size.height;

    // Elastic bulge pulls leftwards ahead of the card edge
    final tension = (dragX / snapThreshold).clamp(0.0, 1.1);
    final bulgeOffset = 34.0 * math.sin(tension * (math.pi / 2));

    final path = Path();

    // Drawing stretchy panel with curved left edge (rubber sheet feel)
    path.moveTo(w, 0);
    path.lineTo(w - dragX, 0);

    // Cubic bezier curving outwards to the left to simulate stretch pull
    path.cubicTo(
      w - dragX - bulgeOffset,
      h * 0.25,
      w - dragX - bulgeOffset,
      h * 0.75,
      w - dragX,
      h,
    );

    path.lineTo(w, h);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RubberActionPainter oldDelegate) {
    return oldDelegate.dragX != dragX ||
        oldDelegate.snapThreshold != snapThreshold;
  }
}

/// Renders the action details inside the background panel (sliding / vibrating delete icon)
class _ActionForegroundLayer extends StatelessWidget {
  const _ActionForegroundLayer({
    required this.dragX,
    required this.snapThreshold,
  });

  final double dragX;
  final double snapThreshold;

  @override
  Widget build(BuildContext context) {
    if (dragX < 20.0) return const SizedBox.shrink();

    final tension = (dragX / snapThreshold).clamp(0.0, 1.0);

    // Vibrate/shiver icon as drag reaches snapping point (tension warning)
    double shakeX = 0.0;
    if (dragX >= snapThreshold - 24.0) {
      final t = DateTime.now().millisecondsSinceEpoch * 0.05;
      shakeX = 2.4 * math.sin(t);
    }

    // Scale icon up as we pull
    final iconScale = 0.6 + (tension * 0.45);
    final iconOpacity = (tension * 1.5).clamp(0.0, 1.0);

    return Stack(
      children: [
        Positioned(
          right:
              (dragX / 2) - 14.0 + shakeX, // Center icon in the revealed slot
          top: 0,
          bottom: 0,
          child: Opacity(
            opacity: iconOpacity,
            child: Transform.scale(
              scale: iconScale,
              child: const Icon(
                Icons.delete_sweep_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The main card item widget
class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task});

  final TaskData task;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF13141C), // Slate card base
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
          width: 1.0,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          // Graphic bullet node
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFC5A880), // Gold bullet
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  task.category,
                  style: TextStyle(
                    color: const Color(0xFFC5A880).withValues(alpha: 0.85),
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  task.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            task.time,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.24),
              fontSize: 10,
              fontFamily: 'Courier',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Global Particle Painter overlay that renders sparks across the entire canvas
class _ParticleOverlayPainter extends CustomPainter {
  final List<SwipeParticle> particles;

  _ParticleOverlayPainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    if (particles.isEmpty) return;

    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in particles) {
      canvas.drawCircle(
        p.position,
        p.size,
        paint..color = p.color.withValues(alpha: p.life.clamp(0.0, 1.0)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ParticleOverlayPainter oldDelegate) {
    return oldDelegate.particles.length != particles.length ||
        particles.isNotEmpty;
  }
}

/// Data model representing a single task item
class TaskData {
  final String title;
  final String category;
  final String time;

  double dragX = 0.0;
  bool isDeleting = false;

  late final AnimationController heightController;
  late final Animation<double> heightAnimation;

  TaskData({
    required this.title,
    required this.category,
    required this.time,
    TickerProvider? vsync,
  }) {
    heightController = AnimationController(
      vsync: vsync ?? _DummyTickerProvider(),
      duration: const Duration(milliseconds: 380),
    );
    heightAnimation = CurvedAnimation(
      parent: heightController,
      curve: Curves.easeInOutCubic,
    );
  }

  void dispose() {
    heightController.dispose();
  }
}

class _DummyTickerProvider implements TickerProvider {
  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}

/// Particle model representing sparks flying out on deletion snap
class SwipeParticle {
  Offset position;
  Offset velocity;
  double size;
  double life; // 1.0 -> 0.0
  final Color color;

  SwipeParticle({
    required this.position,
    required this.velocity,
    required this.size,
    required this.life,
    required this.color,
  });

  void update() {
    position += velocity;
    // Friction & light gravity
    velocity = Offset(velocity.dx * 0.93, velocity.dy * 0.93 + 0.14);
    life -= 0.038;
  }
}
