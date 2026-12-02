import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const PortalNavigationApp());

class PortalNavigationApp extends StatelessWidget {
  const PortalNavigationApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true),
    home: const PortalNavigationDemo(),
  );
}

/// A deterministic eight-second journey through a circular destination portal.
class PortalNavigationDemo extends StatefulWidget {
  const PortalNavigationDemo({super.key, this.autoPlay = true});
  final bool autoPlay;
  @override
  State<PortalNavigationDemo> createState() => _PortalNavigationDemoState();
}

class _PortalNavigationDemoState extends State<PortalNavigationDemo>
    with TickerProviderStateMixin {
  late final AnimationController _journey = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );
  late final AnimationController _portal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  bool _manual = false;
  bool _reduced = false;
  bool _entered = false;
  double get _progress {
    if (_manual || _reduced) return _portal.value;
    final s = _journey.value * 8;
    if (s < 1) return 0;
    if (s < 2.8) return Curves.easeInOutCubic.transform((s - 1) / 1.8);
    if (s < 5.5) return 1;
    if (s < 7.2) return 1 - Curves.easeInOutCubic.transform((s - 5.5) / 1.7);
    return 0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced) {
      _journey.stop();
      _portal.stop();
      _portal.value = _entered ? 1 : 0;
    } else if (widget.autoPlay && !_manual && !_journey.isAnimating) {
      _journey.repeat();
    }
  }

  @override
  void didUpdateWidget(PortalNavigationDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.autoPlay != widget.autoPlay) {
      _journey.stop();
      _manual = false;
      _entered = false;
      _portal.value = 0;
      if (widget.autoPlay && !_reduced) _journey.repeat();
    }
  }

  void _navigate(bool enter) {
    final p = _progress;
    _journey.stop();
    _portal.stop();
    setState(() {
      _manual = true;
      _entered = enter;
      _portal.value = p;
    });
    if (_reduced) {
      _portal.value = enter ? 1 : 0;
    } else {
      _portal.animateTo(enter ? 1 : 0, curve: Curves.easeInOutCubic);
    }
  }

  void _replay() {
    _journey.stop();
    _portal.stop();
    setState(() {
      _manual = false;
      _entered = false;
      _portal.value = 0;
      _journey.value = 0;
    });
    if (!_reduced) {
      if (widget.autoPlay) {
        _journey.repeat();
      } else {
        _journey.forward();
      }
    }
  }

  @override
  void dispose() {
    _journey.dispose();
    _portal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF070C14),
    body: AnimatedBuilder(
      animation: Listenable.merge([_journey, _portal]),
      builder: (context, _) => LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final center = Offset(size.width / 2, size.height * .49);
          final initial = math.min(size.width * .28, 116.0);
          final p = _progress;
          // A brief compression gives the opening a tactile press before expansion.
          final reveal = ((p - .035) / .965).clamp(0.0, 1.0);
          final compression = p < .035
              ? math.sin(p / .035 * math.pi) * initial * .08
              : 0.0;
          final radius =
              initial -
              compression +
              (size.longestSide * 1.5 - initial) * reveal;
          final inside = p > .6;
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: CustomPaint(painter: _Atmosphere())),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ELSEWHERE',
                        style: TextStyle(
                          fontSize: 13,
                          letterSpacing: 5,
                          color: Color(0xFF9DAEC7),
                        ),
                      ),
                      const SizedBox(height: 36),
                      const Text(
                        'A little escape.',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'One touch. A world away.',
                        style: TextStyle(
                          color: Color(0xFF7E8CA4),
                          fontSize: 15,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        '01  /  THE QUIET COLLECTION',
                        style: TextStyle(
                          color: Color(0xFF6D809A),
                          fontSize: 10,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Lunar coast',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'A place to slow down.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF8A9AB1),
                        ),
                      ),
                      const SizedBox(height: 90),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: ClipPath(
                  clipper: _PortalClipper(center, radius),
                  child: CustomPaint(
                    painter: _Coast(
                      progress: p,
                      center: center,
                      initial: initial,
                    ),
                  ),
                ),
              ),
              if (p < .98)
                Positioned.fromRect(
                  rect: Rect.fromCircle(center: center, radius: radius),
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(
                            0xFFB7F6FF,
                          ).withValues(alpha: 1 - p),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF62D5EE,
                            ).withValues(alpha: .38 * (1 - p)),
                            blurRadius: 34,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (!inside)
                Positioned.fromRect(
                  rect: Rect.fromCircle(center: center, radius: initial),
                  child: Semantics(
                    label: 'Enter Lunar coast',
                    button: true,
                    child: GestureDetector(
                      key: const ValueKey('portal-thumbnail'),
                      onTap: () => _navigate(true),
                      behavior: HitTestBehavior.opaque,
                      child: const Center(
                        child: Icon(
                          Icons.north_east_rounded,
                          color: Colors.white70,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ),
              if (inside)
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Opacity(
                      opacity: ((p - .6) / .4).clamp(0, 1),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'YOU HAVE ARRIVED',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 4,
                              color: Color(0xFFBEDEEB),
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'Lunar\ncoast.',
                            style: TextStyle(
                              fontSize: 60,
                              height: 1,
                              fontWeight: FontWeight.w300,
                              letterSpacing: -3,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Leave the noise behind.',
                            style: TextStyle(
                              color: Color(0xFFBCD5DE),
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 90),
                        ],
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 28,
                right: 28,
                bottom: MediaQuery.paddingOf(context).bottom + 24,
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: ValueKey(
                          inside ? 'portal-return' : 'portal-enter',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: inside
                              ? const Color(0xFF133A4C)
                              : const Color(0xFFB8EDFA),
                          foregroundColor: inside
                              ? Colors.white
                              : const Color(0xFF0A2232),
                          minimumSize: const Size(0, 50),
                        ),
                        onPressed: () => _navigate(!inside),
                        icon: Icon(
                          inside
                              ? Icons.west_rounded
                              : Icons.north_east_rounded,
                          size: 18,
                        ),
                        label: Text(
                          inside ? 'Return home' : 'Enter the portal',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton.filledTonal(
                      tooltip: 'Replay journey',
                      onPressed: _replay,
                      icon: const Icon(Icons.replay_rounded),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _PortalClipper extends CustomClipper<Path> {
  const _PortalClipper(this.center, this.radius);
  final Offset center;
  final double radius;
  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  @override
  bool shouldReclip(_PortalClipper oldClipper) =>
      oldClipper.radius != radius || oldClipper.center != center;
}

class _Atmosphere extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(.2, -.1),
          radius: 1,
          colors: [Color(0xFF172A40), Color(0xFF070C14)],
        ).createShader(Offset.zero & size),
    );
    for (var i = 0; i < 35; i++) {
      canvas.drawCircle(
        Offset(
          ((i * 73 + 17) % 311) / 311 * size.width,
          ((i * 131 + 23) % 701) / 701 * size.height,
        ),
        i % 3 == 0 ? 1 : .5,
        Paint()..color = const Color(0xFF6685A3).withValues(alpha: .3),
      );
    }
  }

  @override
  bool shouldRepaint(_Atmosphere oldDelegate) => false;
}

class _Coast extends CustomPainter {
  const _Coast({
    required this.progress,
    required this.center,
    required this.initial,
  });
  final double progress;
  final Offset center;
  final double initial;
  @override
  void paint(Canvas canvas, Size size) {
    final thumbnailScale = initial * 2 / size.height;
    final scale = thumbnailScale + (1 - thumbnailScale) * progress;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.translate(-size.width / 2, -size.height / 2);
    canvas.drawRect(
      Rect.fromLTWH(
        -size.width * 4,
        -size.height * 4,
        size.width * 9,
        size.height * 9,
      ),
      Paint()..color = const Color(0xFF092F48),
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF071D38), Color(0xFF427F9B), Color(0xFF0D3849)],
        ).createShader(Offset.zero & size),
    );
    for (var i = 0; i < 65; i++) {
      canvas.drawCircle(
        Offset(
          ((i * 83 + 19) % 337) / 337 * size.width,
          ((i * 47 + 8) % 199) / 199 * size.height * .42,
        ),
        .7 + i % 3 * .3,
        Paint()..color = Colors.white.withValues(alpha: .3 + i % 4 * .12),
      );
    }
    final moon = Offset(size.width * .71 - progress * 12, size.height * .27);
    canvas.drawCircle(
      moon,
      size.width * .1,
      Paint()
        ..color = const Color(0xFFE7F7EF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawCircle(
      moon,
      size.width * .077,
      Paint()..color = const Color(0xFFECF8ED),
    );
    final horizon = size.height * .54;
    canvas.drawRect(
      Rect.fromLTWH(-size.width * 4, horizon, size.width * 9, size.height * 5),
      Paint()..color = const Color(0xFF123F50),
    );
    for (var i = 0; i < 27; i++) {
      final y = horizon + i * i * .58;
      final width = 8 + i * 4.5;
      final x = moon.dx + math.sin(i * 2.2) * i * 1.4;
      canvas.drawLine(
        Offset(x - width / 2, y),
        Offset(x + width / 2, y),
        Paint()
          ..color = const Color(
            0xFFA7DBD7,
          ).withValues(alpha: .24 * (1 - i / 33))
          ..strokeWidth = 1.4,
      );
    }
    for (var layer = 0; layer < 3; layer++) {
      final path = Path()..moveTo(-size.width, size.height);
      for (var i = -10; i <= 20; i++) {
        path.lineTo(
          i / 10 * size.width,
          size.height * (.70 + layer * .075) +
              math.sin(i * .7 + layer * 1.8) * size.height * .035 +
              progress * layer * 8,
        );
      }
      path.lineTo(size.width * 2, size.height * 2);
      path.lineTo(-size.width, size.height * 2);
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..color = [
            const Color(0xFF174659),
            const Color(0xFF0C2D40),
            const Color(0xFF071B2C),
          ][layer],
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Coast oldDelegate) =>
      progress != oldDelegate.progress ||
      center != oldDelegate.center ||
      initial != oldDelegate.initial;
}
