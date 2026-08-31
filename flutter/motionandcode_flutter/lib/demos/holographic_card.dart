import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

void main() {
  runApp(const Holographic3DCardApp());
}

class Holographic3DCardApp extends StatelessWidget {
  const Holographic3DCardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Holographic 3D Card',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF07070A),
        fontFamily: '.AppleSystemUIFont',
      ),
      home: const Holographic3DCardDemo(),
    );
  }
}

class Holographic3DCardDemo extends StatefulWidget {
  const Holographic3DCardDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<Holographic3DCardDemo> createState() => _Holographic3DCardDemoState();
}

class _Holographic3DCardDemoState extends State<Holographic3DCardDemo>
    with TickerProviderStateMixin {
  // Controller for manual gesture spring-back
  late final AnimationController _resetController;

  // Controller for autoplay loop
  late final AnimationController _autoPlayController;

  // Controller for ambient lighting pulse
  late final AnimationController _ambientController;

  // Interactivity state
  double _tiltX = 0.0; // rotation around X axis (pitch)
  double _tiltY = 0.0; // rotation around Y axis (yaw)
  double _shinePositionX = 0.5;
  double _shinePositionY = 0.5;
  bool _isHovering = false;
  bool _manualOverride = false;
  Timer? _resumeTimer;

  // Animation values for spring-back
  late Animation<double> _resetXAnim;
  late Animation<double> _resetYAnim;

  @override
  void initState() {
    super.initState();

    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _autoPlayController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);

    if (widget.autoPlay) {
      _startAutoPlay();
    }

    _autoPlayController.addListener(() {
      if (!_manualOverride && widget.autoPlay) {
        final t = _autoPlayController.value * 2 * math.pi;
        setState(() {
          // Circular orbit trajectory for tilting
          _tiltX = math.sin(t) * 0.18; // pitch
          _tiltY = math.cos(t) * 0.22; // yaw

          // Shine position moves opposite/along the orbit
          _shinePositionX = 0.5 + math.cos(t) * 0.4;
          _shinePositionY = 0.5 + math.sin(t * 1.5) * 0.3;
        });
      }
    });
  }

  void _startAutoPlay() {
    _autoPlayController.repeat();
  }

  @override
  void dispose() {
    _resetController.dispose();
    _autoPlayController.dispose();
    _ambientController.dispose();
    _resumeTimer?.cancel();
    super.dispose();
  }

  void _handlePanUpdate(DragUpdateDetails details, Size cardSize) {
    _resumeTimer?.cancel();
    _resetController.stop();
    setState(() {
      _manualOverride = true;
      _isHovering = true;

      // Local coordinate calculations relative to center of the card
      final localPos = details.localPosition;
      final centerX = cardSize.width / 2;
      final centerY = cardSize.height / 2;

      // Normalized coordinates from -1.0 to 1.0
      final normalizedX = ((localPos.dx - centerX) / centerX).clamp(-1.0, 1.0);
      final normalizedY = ((localPos.dy - centerY) / centerY).clamp(-1.0, 1.0);

      // Map to tilt angles (pitch and yaw)
      // Dragging right (positive normalizedX) should rotate around Y axis positively (yaw)
      // Dragging down (positive normalizedY) should rotate around X axis negatively (pitch)
      _tiltX = -normalizedY * 0.24; // pitch
      _tiltY = normalizedX * 0.28; // yaw

      // Update shine position to track finger directly
      _shinePositionX = (localPos.dx / cardSize.width).clamp(0.0, 1.0);
      _shinePositionY = (localPos.dy / cardSize.height).clamp(0.0, 1.0);
    });
  }

  void _handlePanEnd(DragEndDetails details) {
    setState(() {
      _isHovering = false;
    });

    // Spring back to center using AnimationController
    _resetXAnim = Tween<double>(begin: _tiltX, end: 0.0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOutBack),
    );
    _resetYAnim = Tween<double>(begin: _tiltY, end: 0.0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOutBack),
    );

    _resetController.forward(from: 0.0).then((_) {
      if (mounted && _manualOverride && widget.autoPlay) {
        // Wait 2 seconds of inactivity before resuming autoplay loop
        _resumeTimer = Timer(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() => _manualOverride = false);
            _autoPlayController.forward(from: 0.0);
            _startAutoPlay();
          }
        });
      }
    });

    _resetController.addListener(_onResetTick);
  }

  void _onResetTick() {
    if (_resetController.isAnimating) {
      setState(() {
        _tiltX = _resetXAnim.value;
        _tiltY = _resetYAnim.value;

        // Slowly slide shine back to center
        _shinePositionX = lerpDouble(_shinePositionX, 0.5, 0.1) ?? 0.5;
        _shinePositionY = lerpDouble(_shinePositionY, 0.5, 0.1) ?? 0.5;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final cardWidth = math.min(screenSize.width - 48, 380.0);
    final cardHeight = cardWidth * 1.58; // Standard trading/tarot card ratio
    final cardSize = Size(cardWidth, cardHeight);

    return Scaffold(
      body: Stack(
        children: [
          // Ambient Glow Background
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _ambientController,
              builder: (context, child) {
                final pulse = _ambientController.value;
                return Stack(
                  children: [
                    // Deep galactic background
                    Container(color: const Color(0xFF07070D)),
                    // Neon nebula glows
                    Positioned(
                      top: screenSize.height * 0.15 - (50 * pulse),
                      left: screenSize.width * 0.1 - (40 * pulse),
                      child: Container(
                        width: 320 + (100 * pulse),
                        height: 320 + (100 * pulse),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(
                            0xFFC5A880,
                          ).withValues(alpha: 0.05 + (0.02 * pulse)),
                          // ignore: deprecated_member_use
                          // (Backwards compatibility for older SDKs using blur)
                          backgroundBlendMode: BlendMode.screen,
                        ),
                        child: ImageFiltered(
                          imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: screenSize.height * 0.18 - (60 * pulse),
                      right: screenSize.width * 0.05 - (30 * pulse),
                      child: Container(
                        width: 350 + (80 * pulse),
                        height: 350 + (80 * pulse),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(
                            0xFF1E293B,
                          ).withValues(alpha: 0.10 + (0.02 * pulse)),
                          backgroundBlendMode: BlendMode.screen,
                        ),
                        child: ImageFiltered(
                          imageFilter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                    ),
                    // Grid pattern overlay
                    const Positioned.fill(child: _GridBackdrop()),
                  ],
                );
              },
            ),
          ),

          // Main Interactive Area
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  // The 3D Interactive Stack
                  GestureDetector(
                    onPanUpdate: (details) =>
                        _handlePanUpdate(details, cardSize),
                    onPanEnd: _handlePanEnd,
                    child: Center(
                      child: SizedBox(
                        width: cardWidth,
                        height: cardHeight,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // 1. Dynamic Drop Shadow (moves inversely to tilt)
                            Positioned(
                              left: 12 - (_tiltY * 55),
                              top: 24 + (_tiltX * 55),
                              right: 12 + (_tiltY * 55),
                              bottom: -8 - (_tiltX * 55),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF000000).withValues(
                                        alpha: _isHovering ? 0.65 : 0.45,
                                      ),
                                      blurRadius: _isHovering ? 38 : 24,
                                      spreadRadius: _isHovering ? 2 : -2,
                                    ),
                                    BoxShadow(
                                      color: const Color(0xFFC5A880).withValues(
                                        alpha: _isHovering ? 0.12 : 0.06,
                                      ),
                                      blurRadius: _isHovering ? 48 : 32,
                                      spreadRadius: _isHovering ? -2 : -6,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // 2. The Card Container with 3D Rotation applied
                            Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.0016) // Perspective
                                ..rotateX(_tiltX) // Pitch (vertical tilt)
                                ..rotateY(_tiltY), // Yaw (horizontal tilt)
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    width: 1.2,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Stack(
                                  children: [
                                    // A. Base Metallic Card Face
                                    const Positioned.fill(
                                      child: _CardBaseFace(),
                                    ),

                                    // B. Circuit/Cyberpunk Geometry Background (Parallax layer 1)
                                    Positioned.fill(
                                      child: Transform.translate(
                                        offset: Offset(
                                          _tiltY * 22,
                                          -_tiltX * 22,
                                        ),
                                        child: const _CardCircuitPattern(),
                                      ),
                                    ),

                                    // C. Card Rich Content & Typography (Parallax layer 2)
                                    Positioned.fill(
                                      child: Transform.translate(
                                        offset: Offset(
                                          _tiltY * 34,
                                          -_tiltX * 34,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(24.0),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              // Header: Logo & Title
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'MOTION & CODE',
                                                        style: TextStyle(
                                                          color: Colors.white
                                                              .withValues(
                                                                alpha: 0.65,
                                                              ),
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          letterSpacing: 2.8,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      const Text(
                                                        'CREATOR PASS',
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 15,
                                                          fontWeight:
                                                              FontWeight.w300,
                                                          letterSpacing: 1.2,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Container(
                                                    width: 32,
                                                    height: 32,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      gradient:
                                                          const LinearGradient(
                                                            colors: [
                                                              Color(0xFFC5A880),
                                                              Color(0xFFE5D4C0),
                                                            ],
                                                            begin: Alignment
                                                                .topLeft,
                                                            end: Alignment
                                                                .bottomRight,
                                                          ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color:
                                                              const Color(
                                                                0xFFC5A880,
                                                              ).withValues(
                                                                alpha: 0.25,
                                                              ),
                                                          blurRadius: 8,
                                                          offset: const Offset(
                                                            0,
                                                            2,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    child: const Icon(
                                                      Icons.bolt_rounded,
                                                      color: Colors.white,
                                                      size: 18,
                                                    ),
                                                  ),
                                                ],
                                              ),

                                              const Spacer(flex: 2),

                                              // Middle: Floating Microchip Graphic (Parallax Layer 3)
                                              Center(
                                                child: Transform.translate(
                                                  offset: Offset(
                                                    _tiltY * 15,
                                                    -_tiltX * 15,
                                                  ),
                                                  child:
                                                      const _HolographicChip(),
                                                ),
                                              ),

                                              const Spacer(flex: 3),

                                              // Bottom: Account Name & Member ID
                                              const Text(
                                                'AFTAAB',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 1.5,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    'ID: #8420-9943',
                                                    style: TextStyle(
                                                      color: Colors.white
                                                          .withValues(
                                                            alpha: 0.5,
                                                          ),
                                                      fontSize: 11,
                                                      fontFamily: 'Courier',
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      letterSpacing: 1.2,
                                                    ),
                                                  ),
                                                  Text(
                                                    'VERIFIED',
                                                    style: TextStyle(
                                                      color: const Color(
                                                        0xFFC5A880,
                                                      ).withValues(alpha: 0.85),
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      letterSpacing: 2.0,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),

                                    // D. Holographic Shine Overlay
                                    Positioned.fill(
                                      child: _HolographicShineOverlay(
                                        shineX: _shinePositionX,
                                        shineY: _shinePositionY,
                                        tiltX: _tiltX,
                                        tiltY: _tiltY,
                                      ),
                                    ),

                                    // E. Inner Glass Border Glare
                                    Positioned.fill(
                                      child: IgnorePointer(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                            border: Border.all(
                                              color: Colors.white.withValues(
                                                alpha:
                                                    0.08 +
                                                    (math.max(
                                                          _tiltX.abs(),
                                                          _tiltY.abs(),
                                                        ) *
                                                        0.4),
                                              ),
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Footer Controls / Showcase Helpers
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                widget.autoPlay
                                    ? Icons.loop_rounded
                                    : Icons.gesture_rounded,
                                color: const Color(0xFFC5A880),
                                size: 14,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                widget.autoPlay
                                    ? (_manualOverride
                                          ? 'MANUAL MODE (PAUSED)'
                                          : 'PREVIEW MODE (LOOPING)')
                                    : 'MANUAL INTERACTIVE MODE',
                                style: const TextStyle(
                                  color: Color(0xFF8E8EA0),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.0,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _manualOverride
                                ? 'Release to automatically resume orbital rotation...'
                                : 'Drag anywhere on the card to inspect tilt dynamics.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.35),
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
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

/// Backgound Grid pattern to show perspective movement
class _GridBackdrop extends StatelessWidget {
  const _GridBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: CustomPaint(painter: _GridPainter()));
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.02)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    const spacing = 36.0;

    // Draw vertical lines
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Draw horizontal lines
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Base face of the card with a rich carbon-like dark gradient
class _CardBaseFace extends StatelessWidget {
  const _CardBaseFace();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF13131B),
            const Color(0xFF191A26),
            const Color(0xFF0F0F14),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.0, 0.48, 1.0],
        ),
      ),
    );
  }
}

/// Circuit board or futuristic geometry detailing
class _CardCircuitPattern extends StatelessWidget {
  const _CardCircuitPattern();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: CustomPaint(painter: _CircuitPainter()));
  }
}

class _CircuitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintGrid = Paint()
      ..color = const Color(0xFF374151).withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final paintAccent = Paint()
      ..color = const Color(0xFFC5A880).withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Draw stylized circle orbits in top right
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.15),
      45,
      paintGrid,
    );
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.15),
      75,
      paintGrid,
    );

    // Draw circuitry paths
    final path1 = Path()
      ..moveTo(0, size.height * 0.6)
      ..lineTo(size.width * 0.35, size.height * 0.6)
      ..lineTo(size.width * 0.5, size.height * 0.72)
      ..lineTo(size.width * 0.5, size.height * 0.88)
      ..lineTo(size.width * 0.72, size.height * 0.88);
    canvas.drawPath(path1, paintGrid);

    final path2 = Path()
      ..moveTo(size.width, size.height * 0.32)
      ..lineTo(size.width * 0.65, size.height * 0.32)
      ..lineTo(size.width * 0.45, size.height * 0.18)
      ..lineTo(size.width * 0.2, size.height * 0.18);
    canvas.drawPath(path2, paintAccent);

    // Minor decorative dots
    canvas.drawCircle(
      Offset(size.width * 0.35, size.height * 0.6),
      3,
      paintGrid..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset(size.width * 0.65, size.height * 0.32),
      3,
      paintAccent..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A glowing futuristic microchip at the center of the card
class _HolographicChip extends StatelessWidget {
  const _HolographicChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 86,
      height: 72,
      decoration: BoxDecoration(
        color: const Color(0xFF1C1D2A).withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC5A880).withValues(alpha: 0.08),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Inner circuit patterns
          Positioned.fill(child: CustomPaint(painter: _ChipPainter())),
          // Central glow dot
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFC5A880).withValues(alpha: 0.95),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFC5A880).withValues(alpha: 0.5),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.fingerprint_rounded,
              color: Colors.black,
              size: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final cx = size.width / 2;
    final cy = size.height / 2;

    // Draw horizontal chip traces
    canvas.drawLine(Offset(8, cy - 14), Offset(cx - 14, cy - 14), paint);
    canvas.drawLine(Offset(8, cy), Offset(cx - 14, cy), paint);
    canvas.drawLine(Offset(8, cy + 14), Offset(cx - 14, cy + 14), paint);

    canvas.drawLine(
      Offset(size.width - 8, cy - 14),
      Offset(cx + 14, cy - 14),
      paint,
    );
    canvas.drawLine(Offset(size.width - 8, cy), Offset(cx + 14, cy), paint);
    canvas.drawLine(
      Offset(size.width - 8, cy + 14),
      Offset(cx + 14, cy + 14),
      paint,
    );

    // Draw vertical chip traces
    canvas.drawLine(Offset(cx - 18, 6), Offset(cx - 18, cy - 12), paint);
    canvas.drawLine(Offset(cx, 6), Offset(cx, cy - 12), paint);
    canvas.drawLine(Offset(cx + 18, 6), Offset(cx + 18, cy - 12), paint);

    canvas.drawLine(
      Offset(cx - 18, size.height - 6),
      Offset(cx - 18, cy + 12),
      paint,
    );
    canvas.drawLine(Offset(cx, size.height - 6), Offset(cx, cy + 12), paint);
    canvas.drawLine(
      Offset(cx + 18, size.height - 6),
      Offset(cx + 18, cy + 12),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Renders a complex iridescent holographic shine overlay that reacts to tilting
class _HolographicShineOverlay extends StatelessWidget {
  const _HolographicShineOverlay({
    required this.shineX,
    required this.shineY,
    required this.tiltX,
    required this.tiltY,
  });

  final double shineX;
  final double shineY;
  final double tiltX;
  final double tiltY;

  @override
  Widget build(BuildContext context) {
    // Holographic intensity increases with high tilt angles
    final tiltMagnitude = math.sqrt(tiltX * tiltX + tiltY * tiltY);
    final shineOpacity = (0.28 + (tiltMagnitude * 0.6)).clamp(0.18, 0.72);

    return IgnorePointer(
      child: ShaderMask(
        shaderCallback: (bounds) {
          // Dynamic sweep center moves across bounds based on touch position
          return RadialGradient(
            center: Alignment((shineX * 2) - 1.0, (shineY * 2) - 1.0),
            radius: 1.4,
            colors: [
              Colors.white.withValues(alpha: shineOpacity * 0.8),
              Colors.white.withValues(alpha: shineOpacity * 0.45),
              const Color(0xFFC5A880).withValues(alpha: shineOpacity * 0.18),
              Colors.white.withValues(alpha: shineOpacity * 0.08),
              Colors.transparent,
            ],
            stops: const [0.0, 0.18, 0.42, 0.65, 1.0],
          ).createShader(bounds);
        },
        blendMode: BlendMode.colorDodge,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.12),
                Colors.transparent,
                Colors.white.withValues(alpha: 0.08),
              ],
              begin: Alignment(-1.0 + (shineX * 0.5), -1.0 + (shineY * 0.5)),
              end: Alignment(1.0 - (shineX * 0.5), 1.0 - (shineY * 0.5)),
            ),
          ),
        ),
      ),
    );
  }
}
