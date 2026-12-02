import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const AddToCartButtonApp());

class AddToCartButtonApp extends StatelessWidget {
  const AddToCartButtonApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    home: const AddToCartButtonDemo(),
  );
}

class AddToCartButtonDemo extends StatefulWidget {
  const AddToCartButtonDemo({super.key, this.autoPlay = true});
  final bool autoPlay;
  @override
  State<AddToCartButtonDemo> createState() => _AddToCartButtonDemoState();
}

class _AddToCartButtonDemoState extends State<AddToCartButtonDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cycle;
  bool _reducedAdded = false;
  @override
  void initState() {
    super.initState();
    _cycle =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..addListener(() => setState(() {}))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && widget.autoPlay) {
              _cycle.repeat();
            }
          });
    if (widget.autoPlay) _cycle.repeat();
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  void _add() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _cycle.stop();
      setState(() => _reducedAdded = true);
    } else {
      _reducedAdded = false;
      _cycle.forward(from: .15);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final t = _cycle.value;
    final added = _reducedAdded || (t >= .4 && t < .9);
    final status = added
        ? 'ADDED TO YOUR BAG'
        : t >= .15 && t < .4
        ? 'ON ITS WAY'
        : 'READY WHEN YOU ARE';
    return Scaffold(
      backgroundColor: const Color(0xFF111311),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: SizedBox(
                width: math.min(430, constraints.maxWidth),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 24,
                  ),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'MOTION / 022',
                            style: TextStyle(
                              color: Color(0xFFFFA76C),
                              fontSize: 10,
                              letterSpacing: 2.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Icon(
                            Icons.blur_on_rounded,
                            color: Color(0xFFE8E8DA),
                            size: 22,
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'GOOD THINGS.\nIN THE BAG.',
                          style: TextStyle(
                            fontSize: 42,
                            height: .96,
                            letterSpacing: -2,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFF1F0E5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'One little leap. A whole lot of joy.',
                          style: TextStyle(color: Colors.white38, fontSize: 12),
                        ),
                      ),
                      Expanded(
                        child: CustomPaint(
                          key: const Key('add-cart-scene'),
                          painter: _CartPainter(
                            t: t,
                            reduced: reduced,
                            added: added,
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'STUDIO RUNNER',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Clay / Edition 01',
                                  style: TextStyle(
                                    color: Colors.white38,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            '₹ 4,800',
                            style: TextStyle(
                              fontSize: 18,
                              color: Color(0xFFF1F0E5),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Semantics(
                        key: const Key('add-cart-button'),
                        button: true,
                        label: 'Add Studio Runner to cart',
                        value: added ? '1 item in cart' : 'Cart empty',
                        onTap: _add,
                        child: ExcludeSemantics(
                          child: GestureDetector(
                            onTap: _add,
                            child: Container(
                              height: 64,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFA76C),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    added
                                        ? Icons.check_rounded
                                        : Icons.add_rounded,
                                    color: const Color(0xFF241A12),
                                    size: 23,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    added ? 'ADD AGAIN' : 'ADD TO BAG',
                                    style: const TextStyle(
                                      color: Color(0xFF241A12),
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.6,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        status,
                        key: const Key('add-cart-status'),
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 9,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CartPainter extends CustomPainter {
  const _CartPainter({
    required this.t,
    required this.reduced,
    required this.added,
  });
  final double t;
  final bool reduced;
  final bool added;
  double segment(double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
  @override
  void paint(Canvas canvas, Size size) {
    // A normalized stage keeps the entire arc inside compact gallery phones.
    final scale = math.min(size.width / 330, size.height / 300);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    final cream = Paint()..color = const Color(0xFFF1F0E5);
    final muted = Paint()..color = const Color(0xFF262A25);
    canvas.drawCircle(const Offset(0, -18), 120, muted);
    canvas.drawCircle(
      const Offset(0, -18),
      120,
      Paint()
        ..color = Colors.white10
        ..style = PaintingStyle.stroke,
    );
    final rail = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(-145, 116), const Offset(145, 116), rail);
    for (var i = 0; i < 7; i++) {
      canvas.drawLine(
        Offset(-132 + i * 44, 113),
        Offset(-132 + i * 44, 119),
        rail,
      );
    }
    final flight = Curves.easeInOut.transform(segment(.2, .4));
    final departure = Curves.easeInCubic.transform(segment(.6, .8));
    final reset = Curves.easeInOut.transform(segment(.9, 1));
    var cartX = 60.0;
    var cartY = 90.0;
    if (!reduced) {
      cartX += departure * 220;
      if (t >= .9) cartX = 280 - reset * 220;
      final impact = segment(.4, .54);
      cartY -= math.sin(impact * math.pi * 3) * 10 * (1 - impact);
    }
    canvas.save();
    canvas.translate(cartX, cartY);
    final cartPaint = Paint()
      ..color = const Color(0xFFFFA76C)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(-31, -30)
        ..lineTo(-21, -30)
        ..lineTo(-12, 1)
        ..lineTo(26, 1)
        ..lineTo(33, -22)
        ..lineTo(-18, -22),
      cartPaint,
    );
    canvas.drawCircle(const Offset(-6, 13), 5, cream);
    canvas.drawCircle(const Offset(23, 13), 5, cream);
    if (added) {
      canvas.save();
      canvas.translate(34, -39);
      if (!reduced) {
        final bounce = segment(.4, .52);
        canvas.scale(1 + math.sin(bounce * math.pi) * .3);
      }
      canvas.drawCircle(
        Offset.zero,
        13,
        Paint()..color = const Color(0xFFD7EAB4),
      );
      canvas.save();
      canvas.clipRect(const Rect.fromLTWH(-12, -12, 24, 24));
      _text(
        canvas,
        '1',
        Offset(-4, -8 + (reduced ? 0 : (1 - segment(.4, .48)) * 24)),
        const Color(0xFF182019),
        14,
      );
      canvas.restore();
      canvas.restore();
    }
    canvas.restore();
    // The shoe compresses, follows a parabola, then disappears inside the basket.
    final visible = reduced ? !added : t < .4 || t >= .9;
    if (visible) {
      canvas.save();
      var x = 0.0;
      var y = -35.0;
      var s = 1.0;
      if (!reduced) {
        x = flight * 60;
        y += flight * 104 - math.sin(flight * math.pi) * 100;
        s = 1 - flight * .78;
        if (t >= .9) {
          x = 0;
          y = -35;
          s = reset;
        }
        if (t >= .15 && t < .2) {
          s = 1 - math.sin(segment(.15, .2) * math.pi) * .09;
        }
      }
      canvas.translate(x, y);
      canvas.rotate(reduced ? -.14 : -.14 + flight * .65);
      canvas.scale(s);
      canvas.drawOval(
        const Rect.fromLTWH(-85, 42, 182, 15),
        Paint()..color = Colors.black26,
      );
      final shoe = Path()
        ..moveTo(-86, 22)
        ..lineTo(-78, -39)
        ..quadraticBezierTo(-60, -49, -45, -22)
        ..lineTo(-21, -14)
        ..lineTo(-3, -33)
        ..quadraticBezierTo(7, -39, 20, -26)
        ..lineTo(58, 0)
        ..quadraticBezierTo(97, 5, 100, 23)
        ..quadraticBezierTo(100, 35, 75, 35)
        ..lineTo(-74, 35)
        ..quadraticBezierTo(-89, 34, -86, 22)
        ..close();
      canvas.drawPath(
        shoe,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFC399), Color(0xFFBE5E39)],
          ).createShader(const Rect.fromLTWH(-86, -45, 186, 80)),
      );
      canvas.drawPath(
        Path()
          ..moveTo(-87, 23)
          ..quadraticBezierTo(0, 33, 100, 23)
          ..lineTo(99, 37)
          ..quadraticBezierTo(12, 49, -84, 38)
          ..close(),
        cream,
      );
      canvas.drawPath(
        Path()
          ..moveTo(-54, -11)
          ..lineTo(-27, 12)
          ..lineTo(20, 12)
          ..lineTo(34, -1),
        Paint()
          ..color = const Color(0xFF713D2A)
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      );
      for (var i = 0; i < 4; i++) {
        canvas.drawLine(
          Offset(-6 + i * 10, -21 + i * 5),
          Offset(6 + i * 10, -11 + i * 5),
          Paint()
            ..color = const Color(0xFFF8D9BE)
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      }
      canvas.drawPath(
        Path()
          ..moveTo(-71, -30)
          ..lineTo(-70, 15),
        Paint()
          ..color = const Color(0xFF9B4C31)
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke,
      );
      canvas.restore();
    }
    if (!reduced && t >= .4 && t < .54) {
      final p = segment(.4, .54);
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        final pos = Offset(60, 65) + Offset.fromDirection(a, 24 + p * 30);
        canvas.drawCircle(
          pos,
          2 * (1 - p),
          Paint()..color = const Color(0xFFD7EAB4).withValues(alpha: 1 - p),
        );
      }
    }
    _text(
      canvas,
      '01 / THE EVERYDAY COLLECTION',
      const Offset(-100, 143),
      Colors.white30,
      8,
    );
    canvas.restore();
  }

  void _text(
    Canvas canvas,
    String text,
    Offset offset,
    Color color,
    double fontSize,
  ) {
    final p = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Roboto',
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    p.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _CartPainter oldDelegate) =>
      t != oldDelegate.t ||
      reduced != oldDelegate.reduced ||
      added != oldDelegate.added;
}
