import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

void main() => runApp(const RunwayCutApp());

class RunwayCutApp extends StatelessWidget {
  const RunwayCutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050505),
        fontFamily: 'Helvetica',
      ),
      home: const RunwayCutScene(),
    );
  }
}

class RunwayCutScene extends StatefulWidget {
  const RunwayCutScene({super.key});

  @override
  State<RunwayCutScene> createState() => _RunwayCutSceneState();
}

class _RunwayCutSceneState extends State<RunwayCutScene>
    with SingleTickerProviderStateMixin {
  static const loopDuration = Duration(milliseconds: 9200);
  late final AnimationController _controller;
  Offset _parallax = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: loopDuration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _replay() {
    _controller
      ..stop()
      ..value = 0
      ..repeat();
  }

  void _updateParallax(Offset localPosition, Size size) {
    if (size.isEmpty) return;
    setState(() {
      _parallax = Offset(
        (localPosition.dx / size.width - 0.5).clamp(-0.5, 0.5),
        (localPosition.dy / size.height - 0.5).clamp(-0.5, 0.5),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final viewport = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            onHover: (event) => _updateParallax(event.localPosition, viewport),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _replay,
              onPanUpdate: (details) =>
                  _updateParallax(details.localPosition, viewport),
              child: SafeArea(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final t = _controller.value;
                    final entrance = _ease(t, 0.04, 0.2);
                    final assemble = _ease(t, 0.14, 0.49);
                    final details = _ease(t, 0.43, 0.59);
                    final payoffIn = _ease(t, 0.57, 0.69);
                    final payoffOut = _ease(t, 0.81, 0.88);
                    final exit = _ease(t, 0.85, 0.99);
                    final flash = _pulse(t, 0.5, 0.535, 0.6);
                    final payoffOpacity = (payoffIn * (1 - payoffOut)).clamp(
                      0.0,
                      1.0,
                    );

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        const _FashionBackdrop(),
                        const Positioned(
                          left: -16,
                          top: 92,
                          child: _VerticalRunwayType(),
                        ),
                        Positioned.fill(
                          child: CustomPaint(
                            key: const Key('runway-cut-canvas'),
                            painter: RunwayLookPainter(
                              progress: t,
                              entrance: entrance,
                              assemble: assemble,
                              exit: exit,
                              parallax: _parallax,
                            ),
                          ),
                        ),
                        const Positioned(
                          left: 24,
                          right: 24,
                          top: 20,
                          child: _Header(),
                        ),
                        Positioned(
                          left: 22,
                          top: viewport.height * 0.33,
                          child: Opacity(
                            opacity: (details * (1 - exit)).clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(-18 * (1 - details), 0),
                              child: const _LookNote(
                                index: '01',
                                title: 'STRUCTURE',
                                subtitle: 'CROPPED MOTO',
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 22,
                          top: viewport.height * 0.53,
                          child: Opacity(
                            opacity: (details * (1 - exit)).clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(18 * (1 - details), 0),
                              child: const _LookNote(
                                index: '02',
                                title: 'ATTITUDE',
                                subtitle: 'OXBLOOD / CHROME',
                                alignRight: true,
                              ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: const Alignment(0, 0.68),
                          child: Opacity(
                            key: const Key('fashion-payoff-opacity'),
                            opacity: payoffOpacity,
                            child: Transform.translate(
                              offset: Offset(0, 24 * (1 - payoffIn)),
                              child: const _FashionPayoff(),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: ColoredBox(
                              color: const Color(
                                0xFFF5EDEC,
                              ).withValues(alpha: flash * 0.92),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _ShutterPainter(
                                entrance: entrance,
                                exit: exit,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 24,
                          right: 24,
                          bottom: 18,
                          child: _Footer(progress: t),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

double _ease(double value, double begin, double end) {
  final normalized = ((value - begin) / (end - begin)).clamp(0.0, 1.0);
  return Curves.easeInOutCubic.transform(normalized);
}

double _pulse(double value, double begin, double peak, double end) {
  final rise = _ease(value, begin, peak);
  final fall = _ease(value, peak, end);
  return (rise * (1 - fall)).clamp(0.0, 1.0);
}

class _FashionBackdrop extends StatelessWidget {
  const _FashionBackdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.25, -0.2),
          radius: 1.1,
          colors: [Color(0xFF27151A), Color(0xFF0C090A), Color(0xFF040404)],
          stops: [0, 0.5, 1],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RUNWAY CUT',
              key: Key('runway-title'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.7,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'DIGITAL LOOKBOOK',
              style: TextStyle(
                color: Color(0xFF95868A),
                fontSize: 9,
                letterSpacing: 1.9,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: Color(0xFFB81935),
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
          child: Text(
            '13',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _VerticalRunwayType extends StatelessWidget {
  const _VerticalRunwayType();

  @override
  Widget build(BuildContext context) {
    return RotatedBox(
      quarterTurns: 1,
      child: Text(
        'RUNWAY',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.035),
          fontSize: 92,
          fontWeight: FontWeight.w900,
          letterSpacing: -6,
          height: 0.8,
        ),
      ),
    );
  }
}

class _LookNote extends StatelessWidget {
  const _LookNote({
    required this.index,
    required this.title,
    required this.subtitle,
    this.alignRight = false,
  });

  final String index;
  final String title;
  final String subtitle;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    final alignment = alignRight
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!alignRight) ...[
              Container(width: 26, height: 1, color: const Color(0xFFB81935)),
              const SizedBox(width: 7),
            ],
            Text(
              index,
              style: const TextStyle(
                color: Color(0xFFCC2C49),
                fontSize: 8,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            if (alignRight) ...[
              const SizedBox(width: 7),
              Container(width: 26, height: 1, color: const Color(0xFFB81935)),
            ],
          ],
        ),
        const SizedBox(height: 7),
        Text(
          title,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFF81757A),
            fontSize: 7,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}

class _FashionPayoff extends StatelessWidget {
  const _FashionPayoff();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xE60A0909),
        border: Border.all(color: const Color(0xFF4D4144)),
        borderRadius: BorderRadius.circular(2),
        boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 20)],
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'DRESS LOUD.',
            key: Key('fashion-payoff'),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'ARCHIVE LOOK  /  003',
            style: TextStyle(
              color: Color(0xFFBCAEB2),
              fontSize: 7,
              letterSpacing: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'LOOK 03',
          style: TextStyle(
            color: Color(0xFFD23A54),
            fontSize: 8,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              key: const Key('runway-loop-progress'),
              value: progress,
              minHeight: 2,
              backgroundColor: const Color(0xFF302629),
              valueColor: const AlwaysStoppedAnimation(Color(0xFFB81935)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Text(
          'TAP TO REPLAY',
          style: TextStyle(
            color: Color(0xFF766C70),
            fontSize: 7,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class RunwayLookPainter extends CustomPainter {
  RunwayLookPainter({
    required this.progress,
    required this.entrance,
    required this.assemble,
    required this.exit,
    required this.parallax,
  });

  final double progress;
  final double entrance;
  final double assemble;
  final double exit;
  final Offset parallax;

  @override
  void paint(Canvas canvas, Size size) {
    final minSide = math.min(size.width, size.height);
    final modelHeight = math.min(size.height * 0.6, minSide * 1.24);
    final center = Offset(
      size.width * 0.52 + parallax.dx * 13,
      size.height * 0.48 + parallax.dy * 10,
    );
    final visible = (entrance * (1 - exit)).clamp(0.0, 1.0);

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    _drawEditorialFrame(canvas, size, center, modelHeight, visible);
    _drawDust(canvas, size, visible);
    canvas.save();
    canvas.translate(center.dx, center.dy + 30 * (1 - entrance));
    canvas.scale(0.88 + entrance * 0.12);
    _drawModel(canvas, modelHeight, visible);
    canvas.restore();
    canvas.restore();
  }

  void _drawEditorialFrame(
    Canvas canvas,
    Size size,
    Offset center,
    double height,
    double visible,
  ) {
    final width = math.min(size.width * 0.62, height * 0.58);
    final rect = Rect.fromCenter(
      center: center,
      width: width,
      height: height * 0.96,
    );
    final framePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = const Color(0xFF9A7F86).withValues(alpha: 0.32 * visible);
    canvas.drawRect(rect, framePaint);
    canvas.drawLine(
      Offset(rect.left - 10, rect.top + 34),
      Offset(rect.right + 10, rect.top + 34),
      Paint()
        ..strokeWidth = 1
        ..color = const Color(0xFFB81935).withValues(alpha: 0.7 * visible),
    );
    canvas.drawLine(
      Offset(rect.right - 18, rect.top - 12),
      Offset(rect.right - 18, rect.bottom + 12),
      Paint()
        ..strokeWidth = 0.6
        ..color = Colors.white.withValues(alpha: 0.18 * visible),
    );

    _drawCanvasText(
      canvas,
      '03',
      Offset(rect.left + 8, rect.top + 43),
      8,
      const Color(0xFFBCAAAF).withValues(alpha: visible),
      weight: FontWeight.w700,
    );
    _drawCanvasText(
      canvas,
      'A/W 26',
      Offset(rect.right - 49, rect.bottom - 22),
      7,
      const Color(0xFF8A777D).withValues(alpha: visible),
      letterSpacing: 1.2,
    );
  }

  void _drawModel(Canvas canvas, double h, double visible) {
    final skin = Paint()
      ..color = const Color(0xFFE8B9A8).withValues(alpha: visible);
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.72 * visible);
    final red = Paint()
      ..color = const Color(0xFF9E1731).withValues(alpha: visible);
    final leather = Paint()
      ..shader = ui.Gradient.linear(
        Offset(-h * 0.2, -h * 0.15),
        Offset(h * 0.2, h * 0.22),
        [
          const Color(0xFF3B3034).withValues(alpha: visible),
          const Color(0xFF080708).withValues(alpha: visible),
          const Color(0xFF5A4249).withValues(alpha: visible),
        ],
        const [0, 0.56, 1],
      );

    _drawGroundShadow(canvas, h, visible);
    _drawBackHair(canvas, h, red);
    _drawBaseFigure(canvas, h, skin, shadow);

    final trouserArrival = _stagger(assemble, 0.02, 0.43);
    canvas.save();
    canvas.translate(0, h * 0.28 * (1 - trouserArrival));
    canvas.rotate(0.08 * (1 - trouserArrival));
    _drawTrousers(canvas, h, leather, trouserArrival * visible);
    canvas.restore();

    final bootArrival = _stagger(assemble, 0.18, 0.48);
    _drawBoots(canvas, h, bootArrival * visible);

    _drawTop(canvas, h, visible);
    final jacketArrival = _stagger(assemble, 0.1, 0.5);
    canvas.save();
    canvas.translate(-h * 0.45 * (1 - jacketArrival), 0);
    canvas.rotate(-0.16 * (1 - jacketArrival));
    _drawJacket(canvas, h, leather, jacketArrival * visible);
    canvas.restore();

    _drawHead(canvas, h, skin, red, visible);
    final glassesArrival = _stagger(assemble, 0.48, 0.72);
    canvas.save();
    canvas.translate(h * 0.26 * (1 - glassesArrival), 0);
    _drawGlasses(canvas, h, glassesArrival * visible);
    canvas.restore();

    final chainArrival = _stagger(assemble, 0.58, 0.82);
    _drawChrome(canvas, h, chainArrival * visible);
  }

  void _drawGroundShadow(Canvas canvas, double h, double opacity) {
    final rect = Rect.fromCenter(
      center: Offset(0, h * 0.43),
      width: h * 0.42,
      height: h * 0.055,
    );
    canvas.drawOval(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.black.withValues(alpha: 0.72 * opacity),
            Colors.transparent,
          ],
        ).createShader(rect),
    );
  }

  void _drawBackHair(Canvas canvas, double h, Paint red) {
    final path = Path()
      ..moveTo(-h * 0.095, -h * 0.39)
      ..cubicTo(-h * 0.2, -h * 0.34, -h * 0.15, -h * 0.12, -h * 0.2, h * 0.02)
      ..cubicTo(-h * 0.11, -h * 0.02, -h * 0.08, -h * 0.11, 0, -h * 0.16)
      ..cubicTo(h * 0.08, -h * 0.1, h * 0.11, -h * 0.02, h * 0.18, h * 0.04)
      ..cubicTo(h * 0.15, -h * 0.18, h * 0.19, -h * 0.34, h * 0.075, -h * 0.4)
      ..close();
    canvas.drawShadow(path, const Color(0xAA6E0A20), 18, false);
    canvas.drawPath(path, red);
    final strand = Paint()
      ..color = const Color(0xFFFF4563).withValues(alpha: red.color.a * 0.0022)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    for (var i = -2; i <= 2; i++) {
      final x = i * h * 0.035;
      canvas.drawPath(
        Path()
          ..moveTo(x, -h * 0.38)
          ..quadraticBezierTo(x * 1.8, -h * 0.2, x * 2.2, -h * 0.04),
        strand,
      );
    }
  }

  void _drawBaseFigure(Canvas canvas, double h, Paint skin, Paint shadow) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: h * 0.12, height: h * 0.38),
        Radius.circular(h * 0.04),
      ),
      skin,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -h * 0.285),
        width: h * 0.145,
        height: h * 0.19,
      ),
      skin,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(h * 0.015, -h * 0.27),
        width: h * 0.11,
        height: h * 0.15,
      ),
      Paint()..color = shadow.color.withValues(alpha: 0.08),
    );
  }

  void _drawTop(Canvas canvas, double h, double opacity) {
    final path = Path()
      ..moveTo(-h * 0.075, -h * 0.145)
      ..lineTo(h * 0.075, -h * 0.145)
      ..lineTo(h * 0.09, h * 0.035)
      ..quadraticBezierTo(0, h * 0.065, -h * 0.09, h * 0.035)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFFE9E3DF).withValues(alpha: opacity),
    );
    canvas.drawLine(
      Offset(0, -h * 0.13),
      Offset(0, h * 0.045),
      Paint()
        ..color = const Color(0xFF968C88).withValues(alpha: 0.4 * opacity)
        ..strokeWidth = 0.7,
    );
  }

  void _drawTrousers(Canvas canvas, double h, Paint leather, double opacity) {
    canvas.saveLayer(
      null,
      Paint()..color = Colors.white.withValues(alpha: opacity),
    );
    final left = Path()
      ..moveTo(-h * 0.1, h * 0.02)
      ..lineTo(-h * 0.015, h * 0.015)
      ..lineTo(-h * 0.025, h * 0.19)
      ..lineTo(-h * 0.06, h * 0.41)
      ..lineTo(-h * 0.16, h * 0.41)
      ..lineTo(-h * 0.14, h * 0.15)
      ..close();
    final right = Path()
      ..moveTo(h * 0.015, h * 0.015)
      ..lineTo(h * 0.1, h * 0.02)
      ..lineTo(h * 0.14, h * 0.15)
      ..lineTo(h * 0.16, h * 0.41)
      ..lineTo(h * 0.06, h * 0.41)
      ..lineTo(h * 0.025, h * 0.19)
      ..close();
    canvas.drawPath(left, leather);
    canvas.drawPath(right, leather);
    final seam = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    canvas.drawLine(
      Offset(-h * 0.085, h * 0.06),
      Offset(-h * 0.1, h * 0.36),
      seam,
    );
    canvas.drawLine(
      Offset(h * 0.085, h * 0.06),
      Offset(h * 0.1, h * 0.36),
      seam,
    );
    canvas.restore();
  }

  void _drawBoots(Canvas canvas, double h, double opacity) {
    final paint = Paint()
      ..color = const Color(0xFF070708).withValues(alpha: opacity);
    for (final side in [-1.0, 1.0]) {
      final x = side * h * 0.105;
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, h * 0.425),
          width: h * 0.11,
          height: h * 0.085,
        ),
        Radius.circular(h * 0.018),
      );
      canvas.drawRRect(rect, paint);
      canvas.drawLine(
        Offset(x - h * 0.045, h * 0.44),
        Offset(x + h * 0.045, h * 0.44),
        Paint()
          ..color = const Color(0xFF75646A).withValues(alpha: 0.5 * opacity)
          ..strokeWidth = 1,
      );
    }
  }

  void _drawJacket(Canvas canvas, double h, Paint leather, double opacity) {
    canvas.saveLayer(
      null,
      Paint()..color = Colors.white.withValues(alpha: opacity),
    );
    final body = Path()
      ..moveTo(-h * 0.12, -h * 0.16)
      ..quadraticBezierTo(-h * 0.19, -h * 0.14, -h * 0.18, -h * 0.04)
      ..lineTo(-h * 0.14, h * 0.075)
      ..lineTo(-h * 0.02, h * 0.055)
      ..lineTo(0, -h * 0.06)
      ..lineTo(h * 0.02, h * 0.055)
      ..lineTo(h * 0.14, h * 0.075)
      ..lineTo(h * 0.18, -h * 0.04)
      ..quadraticBezierTo(h * 0.19, -h * 0.14, h * 0.12, -h * 0.16)
      ..lineTo(h * 0.06, -h * 0.18)
      ..lineTo(0, -h * 0.085)
      ..lineTo(-h * 0.06, -h * 0.18)
      ..close();
    canvas.drawPath(body, leather);

    for (final side in [-1.0, 1.0]) {
      final sleeve = Path()
        ..moveTo(side * h * 0.12, -h * 0.145)
        ..lineTo(side * h * 0.2, -h * 0.1)
        ..lineTo(side * h * 0.2, h * 0.13)
        ..lineTo(side * h * 0.135, h * 0.13)
        ..lineTo(side * h * 0.12, -h * 0.05)
        ..close();
      canvas.drawPath(sleeve, leather);
    }

    final zipper = Paint()
      ..color = const Color(0xFFB9AEB0).withValues(alpha: 0.65)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(-h * 0.05, -h * 0.14),
      Offset(h * 0.055, h * 0.05),
      zipper,
    );
    canvas.drawCircle(Offset(h * 0.058, h * 0.052), 2, zipper);
    canvas.restore();
  }

  void _drawHead(
    Canvas canvas,
    double h,
    Paint skin,
    Paint red,
    double opacity,
  ) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -h * 0.29),
        width: h * 0.135,
        height: h * 0.18,
      ),
      skin,
    );
    final fringe = Path()
      ..moveTo(-h * 0.07, -h * 0.34)
      ..quadraticBezierTo(-h * 0.02, -h * 0.42, h * 0.075, -h * 0.35)
      ..lineTo(h * 0.045, -h * 0.3)
      ..lineTo(h * 0.018, -h * 0.35)
      ..lineTo(-h * 0.01, -h * 0.295)
      ..lineTo(-h * 0.04, -h * 0.35)
      ..lineTo(-h * 0.06, -h * 0.29)
      ..close();
    canvas.drawPath(fringe, red);
    canvas.drawLine(
      Offset(-h * 0.02, -h * 0.255),
      Offset(h * 0.025, -h * 0.255),
      Paint()
        ..color = const Color(0xFF78132B).withValues(alpha: 0.75 * opacity)
        ..strokeWidth = 1.2,
    );
  }

  void _drawGlasses(Canvas canvas, double h, double opacity) {
    final lensPaint = Paint()
      ..color = const Color(0xFF111114).withValues(alpha: 0.88 * opacity)
      ..style = PaintingStyle.fill;
    final rim = Paint()
      ..color = const Color(0xFFC6C1C2).withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final side in [-1.0, 1.0]) {
      final rect = Rect.fromCenter(
        center: Offset(side * h * 0.034, -h * 0.3),
        width: h * 0.059,
        height: h * 0.035,
      );
      canvas.drawOval(rect, lensPaint);
      canvas.drawOval(rect, rim);
    }
    canvas.drawLine(
      Offset(-h * 0.006, -h * 0.3),
      Offset(h * 0.006, -h * 0.3),
      rim,
    );
  }

  void _drawChrome(Canvas canvas, double h, double opacity) {
    final chrome = Paint()
      ..color = const Color(0xFFD8D1D3).withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final chain = Path()..moveTo(-h * 0.09, h * 0.055);
    for (var i = 0; i <= 12; i++) {
      final fraction = i / 12;
      chain.lineTo(
        -h * 0.09 + h * 0.18 * fraction,
        h * (0.055 + math.sin(fraction * math.pi) * 0.035),
      );
    }
    canvas.drawPath(chain, chrome);
    for (var i = 0; i < 6; i++) {
      canvas.drawCircle(
        Offset(-h * 0.075 + i * h * 0.03, h * 0.09),
        h * 0.008,
        chrome,
      );
    }
  }

  void _drawDust(Canvas canvas, Size size, double opacity) {
    final random = math.Random(1303);
    for (var i = 0; i < 90; i++) {
      final x = random.nextDouble() * size.width;
      final speed = 0.2 + random.nextDouble() * 0.7;
      final y =
          (random.nextDouble() * size.height + progress * size.height * speed) %
          size.height;
      final red = i % 7 == 0;
      canvas.drawCircle(
        Offset(x, y),
        0.45 + random.nextDouble() * 0.8,
        Paint()
          ..color = (red ? const Color(0xFFCA2542) : Colors.white).withValues(
            alpha: (red ? 0.2 : 0.08) * opacity,
          ),
      );
    }
  }

  double _stagger(double value, double begin, double end) {
    final normalized = ((value - begin) / (end - begin)).clamp(0.0, 1.0);
    return Curves.easeOutBack.transform(normalized);
  }

  void _drawCanvasText(
    Canvas canvas,
    String text,
    Offset offset,
    double size,
    Color color, {
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 0,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: weight,
          letterSpacing: letterSpacing,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant RunwayLookPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.parallax != parallax;
  }
}

class _ShutterPainter extends CustomPainter {
  const _ShutterPainter({required this.entrance, required this.exit});

  final double entrance;
  final double exit;

  @override
  void paint(Canvas canvas, Size size) {
    final introWidth = size.width * (1 - entrance);
    if (introWidth > 0) {
      canvas.drawRect(
        Rect.fromLTWH(size.width - introWidth, 0, introWidth, size.height),
        Paint()..color = const Color(0xFF8F1128),
      );
    }
    if (exit > 0) {
      final width =
          size.width * Curves.easeInCubic.transform(exit.clamp(0.0, 1.0));
      canvas.drawRect(
        Rect.fromLTWH(0, 0, width, size.height),
        Paint()..color = const Color(0xFF8F1128),
      );
      final edge = Paint()
        ..color = const Color(0xFFFF5C73).withValues(alpha: 0.7 * (1 - exit))
        ..strokeWidth = 2;
      canvas.drawLine(Offset(width, 0), Offset(width, size.height), edge);
    }
  }

  @override
  bool shouldRepaint(covariant _ShutterPainter oldDelegate) {
    return oldDelegate.entrance != entrance || oldDelegate.exit != exit;
  }
}
