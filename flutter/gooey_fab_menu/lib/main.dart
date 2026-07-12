import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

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
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _expandAnimation;
  Timer? _loopTimer;
  bool _expanded = false;
  bool _manualOverride = false;

  // The gooey filter matrix (clamps blurred alphas to create liquid mercury effect)
  static const _gooeyMatrix = <double>[
    1.0, 0.0, 0.0, 0.0, 0.0,
    0.0, 1.0, 0.0, 0.0, 0.0,
    0.0, 0.0, 1.0, 0.0, 0.0,
    0.0, 0.0, 0.0, 22.0, -135.0, // Alpha multiplier and threshold offset
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    // Using an elastic/spring-like curve to give organic, fluid tension before snap
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutBack,
      reverseCurve: Curves.easeInBack,
    );

    if (widget.autoPlay) {
      _scheduleLoop(const Duration(milliseconds: 1200));
    }
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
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
      _scheduleLoop(const Duration(milliseconds: 3200)); // Hold open
    } else {
      await _controller.reverse();
      _scheduleLoop(const Duration(milliseconds: 2200)); // Hold closed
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
              animation: _expandAnimation,
              builder: (context, child) {
                // Dim/blur background slightly when menu is expanded
                return Opacity(
                  opacity: (1.0 - (_expandAnimation.value * 0.28)).clamp(0.0, 1.0),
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
                  // Layer 1: Liquid Gooey Background Blobs
                  Positioned.fill(
                    child: _GooeyBackgroundLayer(
                      animation: _expandAnimation,
                      matrix: _gooeyMatrix,
                    ),
                  ),

                  // Layer 2: Sharp Icons & Labels on top (perfectly aligned, no distortion)
                  Positioned.fill(
                    child: _SharpForegroundLayer(
                      animation: _expandAnimation,
                      onTap: _toggleMenu,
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
                          widget.autoPlay ? Icons.loop_rounded : Icons.gesture_rounded,
                          color: const Color(0xFFC5A880),
                          size: 11,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.autoPlay 
                              ? (_manualOverride ? 'MANUAL (PAUSED)' : 'PREVIEW MODE (LOOPING)')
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

/// A Mock feed panel behind the Floating Action Menu to simulate real-world layout
class _MockFeedContent extends StatelessWidget {
  const _MockFeedContent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 86),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 110,
                height: 18,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ],
          ),
          const SizedBox(height: 38),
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

/// Renders the gooey liquid shapes (drawn blurred and sharpened via ColorFilter)
class _GooeyBackgroundLayer extends StatelessWidget {
  const _GooeyBackgroundLayer({
    required this.animation,
    required this.matrix,
  });

  final Animation<double> animation;
  final List<double> matrix;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ColorFiltered(
        colorFilter: ColorFilter.matrix(matrix),
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14, tileMode: TileMode.decal),
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              final t = animation.value;
              
              // Keyframes for vertical bubble positions
              // In closed state, they sit directly on top of the base.
              // In open state, they stack vertically.
              final basePosition = 480.0 - 56.0;
              final child1Y = basePosition - (t * 88.0);
              final child2Y = basePosition - (t * 168.0);
              final child3Y = basePosition - (t * 248.0);

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // Base FAB Background (remains stationary)
                  Positioned(
                    bottom: 0,
                    left: 90 - 28,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC5A880), // Luxury Champagne Gold
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                  // Floating Bubble 1 (Lower menu bubble)
                  Positioned(
                    top: child1Y,
                    left: 90 - 23,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC5A880),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                  // Floating Bubble 2 (Middle menu bubble)
                  Positioned(
                    top: child2Y,
                    left: 90 - 23,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC5A880),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                  // Floating Bubble 3 (Top menu bubble)
                  Positioned(
                    top: child3Y,
                    left: 90 - 23,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC5A880),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Renders the sharp icons and labels on top of the liquid background
class _SharpForegroundLayer extends StatelessWidget {
  const _SharpForegroundLayer({
    required this.animation,
    required this.onTap,
  });

  final Animation<double> animation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;

        // Alignment positions matching the gooey background bubbles
        final basePosition = 480.0 - 56.0;
        final child1Y = basePosition - (t * 88.0);
        final child2Y = basePosition - (t * 168.0);
        final child3Y = basePosition - (t * 248.0);

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Menu Option 1: Capture Photo
            Positioned(
              top: child1Y,
              left: 90 - 23,
              child: _MenuIconItem(
                icon: Icons.camera_alt_rounded,
                opacity: t,
                scale: t,
                label: 'CAMERA',
                labelOffsetX: -78.0,
              ),
            ),

            // Menu Option 2: Record Video
            Positioned(
              top: child2Y,
              left: 90 - 23,
              child: _MenuIconItem(
                icon: Icons.videocam_rounded,
                opacity: t,
                scale: t,
                label: 'VIDEO',
                labelOffsetX: -68.0,
              ),
            ),

            // Menu Option 3: Record Voice
            Positioned(
              top: child3Y,
              left: 90 - 23,
              child: _MenuIconItem(
                icon: Icons.mic_rounded,
                opacity: t,
                scale: t,
                label: 'AUDIO',
                labelOffsetX: -68.0,
              ),
            ),

            // Base FAB Control Button (plus/close morph)
            Positioned(
              bottom: 0,
              left: 90 - 28,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent, // Keeps background transparent to see gooey blob underneath
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 1.0,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(28),
                    child: Center(
                      child: Transform.rotate(
                        angle: t * (math.pi / 4) * 3, // Rotate 135 degrees to form an 'x'
                        child: Icon(
                          Icons.add_rounded,
                          color: Color.lerp(Colors.black, Colors.white, t) ?? Colors.white,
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
    );
  }
}

/// Individual menu items featuring crisp icons and clean fly-out labels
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
            const SizedBox(
              width: 46,
              height: 46,
            ),
            
            // Floating text label (shifted horizontally)
            Positioned(
              left: labelOffsetX,
              child: Opacity(
                opacity: ((opacity - 0.4).clamp(0.0, 1.0) / 0.6).clamp(0.0, 1.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
            Icon(
              icon,
              color: Colors.black,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }
}
