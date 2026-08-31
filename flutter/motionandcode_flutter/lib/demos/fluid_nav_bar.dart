import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const FluidNavBarApp());
}

class FluidNavBarApp extends StatelessWidget {
  const FluidNavBarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fluid Navigation Bar',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0B10),
        fontFamily: '.AppleSystemUIFont',
      ),
      home: const FluidNavBarDemo(),
    );
  }
}

class FluidNavBarDemo extends StatefulWidget {
  const FluidNavBarDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<FluidNavBarDemo> createState() => _FluidNavBarDemoState();
}

class _FluidNavBarDemoState extends State<FluidNavBarDemo>
    with TickerProviderStateMixin {
  late final AnimationController _transitionController;
  late final AnimationController _bounceController;

  Timer? _loopTimer;
  int _selectedIndex = 0;
  int _prevIndex = 0;
  bool _manualOverride = false;

  // Screen widths and layout configurations
  static const double _barWidth = 360.0;
  static const double _barHeight = 66.0;

  @override
  void initState() {
    super.initState();

    _transitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _transitionController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Trigger landing bounce physics once the horizontal slide finishes
        _bounceController.forward(from: 0.0);
      }
    });

    if (widget.autoPlay) {
      _scheduleLoop(const Duration(milliseconds: 1800));
    }
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    _transitionController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  void _scheduleLoop(Duration delay) {
    _loopTimer?.cancel();
    if (!mounted || _manualOverride || !widget.autoPlay) return;
    _loopTimer = Timer(delay, _runLoop);
  }

  void _runLoop() {
    if (!mounted || _manualOverride) return;

    setState(() {
      _prevIndex = _selectedIndex;
      _selectedIndex = (_selectedIndex + 1) % 5;
    });

    _transitionController.forward(from: 0.0);
    _scheduleLoop(const Duration(milliseconds: 2800)); // Hold tab
  }

  void _onTabTapped(int index) {
    if (index == _selectedIndex || _transitionController.isAnimating) return;

    _loopTimer?.cancel();
    _manualOverride = true;

    setState(() {
      _prevIndex = _selectedIndex;
      _selectedIndex = index;
    });

    _transitionController.forward(from: 0.0);
    _resumeLoopAfterDelay();
  }

  void _resumeLoopAfterDelay() {
    if (widget.autoPlay) {
      _loopTimer = Timer(const Duration(milliseconds: 4500), () {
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

          // Mock dashboard content aligned to current selected tab
          Positioned.fill(
            child: _DashboardContent(
              activeIndex: _selectedIndex,
              transitionProgress: _transitionController,
            ),
          ),

          // Floating Island Bottom Navigation Bar
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: SizedBox(
                  width: _barWidth,
                  height:
                      _barHeight +
                      24.0, // Extra top height for floating active bubble
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    clipBehavior: Clip.none,
                    children: [
                      // Layer 1: Curved Navigation Bar Background Custom Paint
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: _barHeight,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([
                            _transitionController,
                            _bounceController,
                          ]),
                          builder: (context, child) {
                            return CustomPaint(
                              painter: _NavBarPainter(
                                prevIndex: _prevIndex,
                                selectedIndex: _selectedIndex,
                                slideProgress: _transitionController.value,
                                bounceProgress: _bounceController.value,
                              ),
                            );
                          },
                        ),
                      ),

                      // Layer 2: Floating Active Tab Bubble Indicator
                      AnimatedBuilder(
                        animation: Listenable.merge([
                          _transitionController,
                          _bounceController,
                        ]),
                        builder: (context, child) {
                          // Calculate horizontal slide position
                          final step = _barWidth / 5;
                          final xPrev = step * _prevIndex + (step / 2);
                          final xCurr = step * _selectedIndex + (step / 2);

                          final slideT = Curves.easeInOutCubic.transform(
                            _transitionController.value,
                          );
                          final xPos = xPrev + (xCurr - xPrev) * slideT;

                          // Calculate vertical arc height (jump physics)
                          final jumpY =
                              -26.0 *
                              math.sin(_transitionController.value * math.pi);

                          // Calculate landing spring bounce (jiggle physics)
                          final bounceY = _bounceController.isAnimating
                              ? 6.0 *
                                    math.sin(
                                      _bounceController.value * math.pi * 3.0,
                                    ) *
                                    (1.0 - _bounceController.value)
                              : 0.0;

                          final yPos =
                              -12.0 +
                              jumpY +
                              bounceY; // Resting is -12 (half out of the bar)

                          return Positioned(
                            left: xPos - 24.0, // Center bubble (radius 24)
                            bottom: _barHeight - 24.0 - yPos,
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(
                                  0xFFC5A880,
                                ), // Luxury Champagne Gold
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFFC5A880,
                                    ).withValues(alpha: 0.35),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _ActiveIcon(
                                  index: _selectedIndex,
                                  slideProgress: _transitionController.value,
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      // Layer 3: Interactive Inactive Icons
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: _barHeight,
                        child: Row(
                          children: List.generate(5, (index) {
                            return Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _onTabTapped(index),
                                child: _InactiveTabIcon(
                                  index: index,
                                  selectedIndex: _selectedIndex,
                                  transitionProgress: _transitionController,
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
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
                      'FLUID NAVIGATION',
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

/// A Mock dashboard feed that changes dynamically based on active nav selection
class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.activeIndex,
    required this.transitionProgress,
  });

  final int activeIndex;
  final Animation<double> transitionProgress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 130, 24, 86),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          // Staggered Title morph
          Text(
            _getTabTitle(activeIndex).toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _getTabSubtitle(activeIndex),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.35),
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: AnimatedBuilder(
              animation: transitionProgress,
              builder: (context, child) {
                // Cross fade between tab contents
                final double fadeVal = transitionProgress.isAnimating
                    ? transitionProgress.value
                    : 1.0;

                return Opacity(
                  opacity: fadeVal.clamp(0.0, 1.0),
                  child: _buildTabWidgets(activeIndex),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getTabTitle(int index) {
    switch (index) {
      case 0:
        return 'Overview';
      case 1:
        return 'Search Matrix';
      case 2:
        return 'Favorites';
      case 3:
        return 'Alert Feeds';
      case 4:
        return 'User Profile';
      default:
        return '';
    }
  }

  String _getTabSubtitle(int index) {
    switch (index) {
      case 0:
        return 'Real-time telemetry and visual statistics.';
      case 1:
        return 'Search query analyzer and keyword grid.';
      case 2:
        return 'Your bookmarked files and highlighted items.';
      case 3:
        return 'System events and push notification history.';
      case 4:
        return 'Account metrics, security keys, and settings.';
      default:
        return '';
    }
  }

  Widget _buildTabWidgets(int index) {
    switch (index) {
      case 0:
        return const _OverviewTab();
      case 1:
        return const _SearchTab();
      default:
        return const _PlaceholderTab();
    }
  }
}

/// Tab Content 1: Overview Dashboard with custom vector chart
class _OverviewTab extends StatelessWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Vector chart block
        Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white.withValues(alpha: 0.02),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.04),
              width: 1.0,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: CustomPaint(painter: _ChartPainter()),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard('TELEMETRY', '99.4%', Colors.greenAccent),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildMetricCard(
                'FPS INDEX',
                '120.0',
                const Color(0xFFC5A880),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withValues(alpha: 0.02),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.04),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.3),
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tab Content 2: Search Grid Card Mockups
class _SearchTab extends StatelessWidget {
  const _SearchTab();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Colors.white.withValues(alpha: 0.02),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.history_rounded,
                color: Color(0xFFC5A880),
                size: 18,
              ),
              const SizedBox(width: 16),
              Text(
                index == 0
                    ? 'flutter_fluid_animation_curves'
                    : (index == 1
                          ? 'custom_painter_bezier_path'
                          : 'spring_jiggle_simulation_dart'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontFamily: 'Courier',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Generic placeholder tab for simple visual separation
class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(2, (index) {
        return Container(
          height: 72,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white.withValues(alpha: 0.015),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.03),
              width: 1.0,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white.withValues(alpha: 0.03),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 110,
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 160,
                    height: 7,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: Colors.white.withValues(alpha: 0.02),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// Custom Painter that draws the vector-sharp curved navigation bar background
class _NavBarPainter extends CustomPainter {
  final int prevIndex;
  final int selectedIndex;
  final double slideProgress;
  final double bounceProgress;

  _NavBarPainter({
    required this.prevIndex,
    required this.selectedIndex,
    required this.slideProgress,
    required this.bounceProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color =
          const Color(0xFF13141C) // Floating bar dark backing
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..isAntiAlias = true;

    final w = size.width;
    final h = size.height;

    // Calculate active slide X coordinate
    final step = w / 5;
    final xPrev = step * prevIndex + (step / 2);
    final xCurr = step * selectedIndex + (step / 2);

    final slideT = Curves.easeInOutCubic.transform(slideProgress);
    final xCenter = xPrev + (xCurr - xPrev) * slideT;

    // Cutout depth: flattens out during jump, bounces on impact landing
    final jumpFactor = math.sin(slideProgress * math.pi);
    final baseDepth =
        24.0 * (1.0 - (jumpFactor * 0.9)); // shallower depth in-flight

    // Spring bounce addition on impact
    final bounceFactor = bounceProgress > 0 && bounceProgress < 1.0
        ? 5.0 *
              math.sin(bounceProgress * math.pi * 3.0) *
              (1.0 - bounceProgress)
        : 0.0;

    final depth = (baseDepth + bounceFactor).clamp(0.0, 32.0);

    // Draw bottom bar path with fluid bezier cutout
    final path = Path();
    const double radius = 20.0; // border radius of floating bar

    // Top-left corner
    path.moveTo(0, radius);
    path.quadraticBezierTo(0, 0, radius, 0);

    // Slide/dip cutout starts at xCenter - 48 and ends at xCenter + 48
    final xLeft = xCenter - 48.0;
    final xRight = xCenter + 48.0;

    if (xLeft > radius) {
      path.lineTo(xLeft, 0);
    } else {
      path.lineTo(radius, 0);
    }

    // Draw dynamic fluid dip (cutout) around current X center
    path.cubicTo(xLeft + 14.0, 0, xCenter - 18.0, depth, xCenter, depth);
    path.cubicTo(xCenter + 18.0, depth, xRight - 14.0, 0, xRight, 0);

    // Top-right corner
    path.lineTo(w - radius, 0);
    path.quadraticBezierTo(w, 0, w, radius);

    // Bottom-right corner
    path.lineTo(w, h - radius);
    path.quadraticBezierTo(w, h, w - radius, h);

    // Bottom-left corner
    path.lineTo(radius, h);
    path.quadraticBezierTo(0, h, 0, h - radius);

    path.close();

    // Draw solid shadow
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18)
        ..style = PaintingStyle.fill,
    );

    // Draw vector background and borders
    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _NavBarPainter oldDelegate) {
    return oldDelegate.prevIndex != prevIndex ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.slideProgress != slideProgress ||
        oldDelegate.bounceProgress != bounceProgress;
  }
}

/// Floating active icon morph widget
class _ActiveIcon extends StatelessWidget {
  const _ActiveIcon({required this.index, required this.slideProgress});

  final int index;
  final double slideProgress;

  @override
  Widget build(BuildContext context) {
    final double scale = slideProgress < 0.5
        ? (1.0 - (slideProgress * 2)) // shrink to 0
        : ((slideProgress - 0.5) * 2); // grow back to 1

    return Transform.scale(
      scale: scale.clamp(0.0, 1.0),
      child: Icon(_getTabIcon(index), color: Colors.black, size: 24),
    );
  }

  IconData _getTabIcon(int index) {
    switch (index) {
      case 0:
        return Icons.home_rounded;
      case 1:
        return Icons.search_rounded;
      case 2:
        return Icons.favorite_rounded;
      case 3:
        return Icons.notifications_rounded;
      case 4:
        return Icons.person_rounded;
      default:
        return Icons.home_rounded;
    }
  }
}

/// Renders the inactive icons with clean visibility morphs
class _InactiveTabIcon extends StatelessWidget {
  const _InactiveTabIcon({
    required this.index,
    required this.selectedIndex,
    required this.transitionProgress,
  });

  final int index;
  final int selectedIndex;
  final Animation<double> transitionProgress;

  @override
  Widget build(BuildContext context) {
    final isSelected = index == selectedIndex;
    final state = context.findAncestorStateOfType<_FluidNavBarDemoState>();
    final prevIndex = state?._prevIndex ?? 0;

    return AnimatedBuilder(
      animation: transitionProgress,
      builder: (context, child) {
        double opacity = 1.0;

        if (isSelected) {
          // Fade out as the bubble jumps on top of it
          opacity = 1.0 - transitionProgress.value;
        } else if (index == prevIndex) {
          // Fade in as the active bubble jumps away from it
          opacity = transitionProgress.value;
        }

        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Icon(
            _getTabIcon(index),
            color: Colors.white.withValues(alpha: 0.38),
            size: 23,
          ),
        );
      },
    );
  }

  IconData _getTabIcon(int index) {
    switch (index) {
      case 0:
        return Icons.home_rounded;
      case 1:
        return Icons.search_rounded;
      case 2:
        return Icons.favorite_rounded;
      case 3:
        return Icons.notifications_rounded;
      case 4:
        return Icons.person_rounded;
      default:
        return Icons.home_rounded;
    }
  }
}

/// Custom painter to draw a beautiful visual telemetry line chart
class _ChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintGrid = Paint()
      ..color = Colors.white.withValues(alpha: 0.02)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Draw horizontal grid lines
    const gridCount = 4;
    final rowStep = size.height / gridCount;
    for (int i = 0; i <= gridCount; i++) {
      final y = i * rowStep;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paintGrid);
    }

    // Chart path definitions
    final path = Path()
      ..moveTo(0, size.height * 0.6)
      ..cubicTo(
        size.width * 0.2,
        size.height * 0.45,
        size.width * 0.35,
        size.height * 0.78,
        size.width * 0.5,
        size.height * 0.38,
      )
      ..cubicTo(
        size.width * 0.65,
        size.height * 0.18,
        size.width * 0.8,
        size.height * 0.58,
        size.width,
        size.height * 0.25,
      );

    // Glowing fill gradient path under chart line
    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFC5A880).withValues(alpha: 0.16),
          const Color(0xFFC5A880).withValues(alpha: 0.0),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // Smooth Chart Line
    final linePaint = Paint()
      ..color = const Color(0xFFC5A880)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..isAntiAlias = true;

    canvas.drawPath(path, linePaint);

    // Highlight dot at end of chart
    canvas.drawCircle(
      Offset(size.width, size.height * 0.25),
      4.0,
      Paint()..color = const Color(0xFFC5A880),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
