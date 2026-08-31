import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const CreditCardFlipApp());

class CreditCardFlipApp extends StatelessWidget {
  const CreditCardFlipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF07080A),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const CreditCardFlipDemo(),
    );
  }
}

class CreditCardFlipDemo extends StatefulWidget {
  const CreditCardFlipDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<CreditCardFlipDemo> createState() => _CreditCardFlipDemoState();
}

class _CreditCardFlipDemoState extends State<CreditCardFlipDemo>
    with TickerProviderStateMixin {
  late final AnimationController _flip;
  late final AnimationController _ambient;
  late final AnimationController _reset;
  Timer? _autoTimer;
  Timer? _resumeTimer;
  double _tiltX = 0;
  double _tiltY = 0;
  double _resetFromX = 0;
  double _resetFromY = 0;

  bool get _showingBack => _flip.value >= 0.5;

  @override
  void initState() {
    super.initState();
    _flip = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..addListener(() => setState(() {}));
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _reset =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 650),
        )..addListener(() {
          final t = Curves.easeOutBack.transform(_reset.value);
          setState(() {
            _tiltX = _resetFromX * (1 - t);
            _tiltY = _resetFromY * (1 - t);
          });
        });
    if (widget.autoPlay) _scheduleAuto(const Duration(milliseconds: 1200));
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _resumeTimer?.cancel();
    _flip.dispose();
    _ambient.dispose();
    _reset.dispose();
    super.dispose();
  }

  void _scheduleAuto(Duration delay) {
    _autoTimer?.cancel();
    _autoTimer = Timer(delay, () {
      if (!mounted || !widget.autoPlay) return;
      _toggle(manual: false);
      _scheduleAuto(const Duration(milliseconds: 3300));
    });
  }

  void _toggle({bool manual = true}) {
    if (manual) {
      _autoTimer?.cancel();
      _resumeTimer?.cancel();
    }
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _flip.value = _showingBack ? 0 : 1;
    } else if (_showingBack) {
      _flip.reverse();
    } else {
      _flip.forward();
    }
    if (manual && widget.autoPlay) {
      _resumeTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) _scheduleAuto(Duration.zero);
      });
    }
  }

  void _onPanUpdate(DragUpdateDetails details, Size size) {
    _autoTimer?.cancel();
    _resumeTimer?.cancel();
    _reset.stop();
    setState(() {
      _tiltY = ((details.localPosition.dx / size.width) - 0.5) * 0.42;
      _tiltX = -((details.localPosition.dy / size.height) - 0.5) * 0.34;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    _resetFromX = _tiltX;
    _resetFromY = _tiltY;
    _reset.forward(from: 0);
    if (widget.autoPlay) {
      _resumeTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) _scheduleAuto(Duration.zero);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _ambient,
        builder: (context, _) {
          final pulse = math.sin(_ambient.value * math.pi * 2);
          return Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Color(0xFF07080A)),
              Positioned(
                left: -100 + pulse * 24,
                top: 80,
                child: _Glow(color: const Color(0xFFFC5C65), size: 330),
              ),
              Positioned(
                right: -120 - pulse * 18,
                bottom: 80,
                child: _Glow(color: const Color(0xFF6C63FF), size: 360),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 52, 24, 30),
                  child: Column(
                    children: [
                      const Text(
                        'OBSIDIAN / 01',
                        style: TextStyle(
                          color: Color(0xFF9C9DA3),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.8,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'A CARD WITH\nTWO STORIES.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          height: 0.92,
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.8,
                        ),
                      ),
                      const Spacer(),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final width = math.min(constraints.maxWidth, 370.0);
                          final size = Size(width, width / 1.586);
                          return Semantics(
                            button: true,
                            excludeSemantics: true,
                            label: 'Credit card',
                            value: _showingBack ? 'Back' : 'Front',
                            hint: 'Tap to flip',
                            onTap: _toggle,
                            child: GestureDetector(
                              key: const Key('credit-card-flip-target'),
                              onTap: _toggle,
                              onPanUpdate: (event) => _onPanUpdate(event, size),
                              onPanEnd: _onPanEnd,
                              child: _buildCard(size),
                            ),
                          );
                        },
                      ),
                      const Spacer(),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          _showingBack ? 'BACK / VERIFIED' : 'FRONT / ACTIVE',
                          key: ValueKey(_showingBack),
                          style: const TextStyle(
                            color: Color(0xFFB4B4BA),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'DRAG TO TILT  •  TAP TO FLIP',
                        key: Key('credit-card-face-label'),
                        style: TextStyle(
                          color: Color(0xFF66676D),
                          fontSize: 9,
                          letterSpacing: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCard(Size size) {
    final angle = _flip.value * math.pi;
    final back = angle > math.pi / 2;
    final faceAngle = back ? angle + math.pi : angle;
    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0014)
      ..rotateX(_tiltX)
      ..rotateY(_tiltY + faceAngle);
    return Transform(
      key: const Key('credit-card-transform'),
      alignment: Alignment.center,
      transform: matrix,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: back ? const _CardBack() : const _CardFront(),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF303136), Color(0xFF0C0D10), Color(0xFF1B1C21)],
          stops: [0, 0.52, 1],
        ),
        border: Border.all(color: Colors.white24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 38,
            offset: Offset(0, 24),
          ),
          BoxShadow(color: Color(0x33FC5C65), blurRadius: 30),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned(right: -50, top: -80, child: _CardHalo()),
            child,
          ],
        ),
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront();

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('MOTION BANK', style: _smallLabel),
                Icon(
                  Icons.waves_rounded,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ],
            ),
            const Spacer(),
            const _Chip(),
            const SizedBox(height: 18),
            const Text(
              '5412  ••••  ••••  2048',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            const Spacer(),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CARD HOLDER', style: _microLabel),
                    SizedBox(height: 4),
                    Text('ALEX MORGAN', style: _smallLabel),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('VALID THRU', style: _microLabel),
                    SizedBox(height: 4),
                    Text('08 / 29', style: _smallLabel),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack();

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 30),
          Container(height: 50, color: const Color(0xFF020203)),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AUTHORIZED SIGNATURE', style: _microLabel),
                const SizedBox(height: 6),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6E0D8),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Alex Morgan',
                          style: TextStyle(
                            color: Color(0xFF26232A),
                            fontStyle: FontStyle.italic,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Text(
                        '728',
                        style: TextStyle(
                          color: Color(0xFF17171A),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'USE OF THIS CARD IS SUBJECT TO THE MOTION BANK AGREEMENT.',
                        style: _microLabel,
                      ),
                    ),
                    SizedBox(width: 20),
                    Icon(Icons.waves_rounded, color: Colors.white70),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          colors: [Color(0xFFF5D28B), Color(0xFF9C7132)],
        ),
        border: Border.all(color: const Color(0xFFFFE5AF), width: 0.7),
      ),
      child: const Icon(
        Icons.grid_view_rounded,
        size: 20,
        color: Color(0xFF6A481D),
      ),
    );
  }
}

class _CardHalo extends StatelessWidget {
  const _CardHalo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            const Color(0xFFFC5C65).withValues(alpha: 0.28),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.14), Colors.transparent],
        ),
      ),
    );
  }
}

const _smallLabel = TextStyle(
  fontSize: 10,
  fontWeight: FontWeight.w800,
  letterSpacing: 1.5,
);
const _microLabel = TextStyle(
  color: Color(0xFF8A8B91),
  fontSize: 7,
  fontWeight: FontWeight.w700,
  letterSpacing: 1.2,
);
