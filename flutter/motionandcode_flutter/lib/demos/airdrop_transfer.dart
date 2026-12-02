import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';

void main() => runApp(const AirDropTransferApp());

class AirDropTransferApp extends StatelessWidget {
  const AirDropTransferApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    home: const AirDropTransferDemo(),
  );
}

class AirDropTransferDemo extends StatefulWidget {
  const AirDropTransferDemo({super.key, this.autoPlay = true});
  final bool autoPlay;
  @override
  State<AirDropTransferDemo> createState() => _AirDropTransferDemoState();
}

// Timeline beats, in seconds of the eight-second loop.
const _loop = 8.0;
const _readyT = .9;
const _liftT = 1.3;
const _dropT = 2.4;
const _absorbedT = 2.9;
const _deliveredT = 4.6;
const _restT = 6.0;
const _exitT = 7.0;

class _AirDropTransferDemoState extends State<AirDropTransferDemo>
    with TickerProviderStateMixin {
  late final AnimationController _cycle =
      AnimationController(
          vsync: this,
          duration: const Duration(seconds: 8),
          animationBehavior: AnimationBehavior.preserve,
        )
        ..addListener(_onTick)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed && !widget.autoPlay) {
            _jump(_restT);
          }
        });

  // Springs a missed drop back to its resting spot.
  late final AnimationController _settle =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 700),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _returnFrom = null;
          _play(_readyT, run: false);
        }
      });

  int _target = _Stage.defaultTarget;
  Offset? _release;
  Offset? _drag;
  Offset? _returnFrom;
  Offset _grab = Offset.zero;
  double _tilt = 0;
  double _lastValue = 0;

  double get _t => _cycle.value * _loop;

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay) {
      _cycle.repeat();
    } else {
      _jump(_readyT);
    }
  }

  @override
  void didUpdateWidget(AirDropTransferDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.autoPlay != widget.autoPlay) {
      if (widget.autoPlay) {
        _cycle.repeat();
      } else {
        _cycle.stop();
        _jump(_readyT);
      }
    }
  }

  void _onTick() {
    // A wrapped loop starts over with the scripted send to the default friend.
    if (_cycle.value < _lastValue) {
      _release = null;
      _target = _Stage.defaultTarget;
    }
    _lastValue = _cycle.value;
  }

  void _jump(double t) {
    _lastValue = t / _loop;
    _cycle.value = t / _loop;
  }

  void _play(double t, {bool run = true}) {
    _jump(t);
    if (widget.autoPlay) {
      _cycle.repeat();
    } else if (run) {
      _cycle.forward();
    }
  }

  void _send() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _cycle.stop();
      _jump(_restT);
    } else {
      _release = null;
      _play(_dropT);
    }
  }

  void _panStart(DragStartDetails details, Size size) {
    final t = _t;
    if (_drag != null || _returnFrom != null) return;
    if (t >= _dropT && t < 7.4) return;
    final point = _Stage.toStage(details.localPosition, size);
    final center = _Stage.cardCenter(t, _target, _release);
    if (!_Stage.cardRect(center).inflate(18).contains(point)) return;
    _cycle.stop();
    setState(() {
      _jump(_liftT);
      _grab = point - center;
      _drag = center;
      _tilt = 0;
    });
  }

  void _panUpdate(DragUpdateDetails details, Size size) {
    if (_drag == null) return;
    setState(() {
      _drag = _Stage.toStage(details.localPosition, size) - _grab;
      _tilt = lerpDouble(
        _tilt,
        (details.delta.dx * .015).clamp(-.22, .22),
        .35,
      )!;
    });
  }

  void _panEnd() {
    final drag = _drag;
    if (drag == null) return;
    final hit = _Stage.hitPerson(drag);
    setState(() {
      _drag = null;
      _tilt = 0;
      if (hit != null) {
        _target = hit;
        _release = drag;
        if (MediaQuery.disableAnimationsOf(context)) {
          _jump(_restT);
        } else {
          _play(_dropT);
        }
      } else {
        _returnFrom = drag;
        _settle.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _cycle.dispose();
    _settle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF080D18),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Center(
            child: SizedBox(
              width: math.min(constraints.maxWidth, 460),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: AnimatedBuilder(
                  animation: Listenable.merge([_cycle, _settle]),
                  builder: (context, child) {
                    final t = _t;
                    final reduced = MediaQuery.disableAnimationsOf(context);
                    final held = _drag != null || _returnFrom != null;
                    final name = _Stage.people[_target].name;
                    final hover = _drag == null
                        ? null
                        : _Stage.hitPerson(_drag!);
                    final delivered = !held && t >= _deliveredT && t < 7.4;
                    final sending = !held && t >= _dropT && t < _deliveredT;
                    final percent =
                        (Curves.easeInOutSine.transform(
                                  ((t - _absorbedT) /
                                          (_deliveredT - _absorbedT))
                                      .clamp(0.0, 1.0),
                                ) *
                                100)
                            .round();
                    final status = delivered
                        ? 'Delivered'
                        : sending
                        ? 'Sending to $name'
                        : hover != null
                        ? 'Release to send'
                        : 'Ready to share';
                    return Column(
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.radar_rounded,
                              color: Color(0xFF83DFFF),
                              size: 22,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'NEARBY / 03',
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 2,
                                color: Color(0xFF92A9BF),
                              ),
                            ),
                            Spacer(),
                            Icon(Icons.more_horiz, color: Color(0xFF92A9BF)),
                          ],
                        ),
                        const SizedBox(height: 28),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Drop it on a friend.',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'One photo. Three people nearby.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF92A9BF),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: _Stage.width / _Stage.height,
                              child: LayoutBuilder(
                                builder: (context, box) {
                                  final size = box.biggest;
                                  return GestureDetector(
                                    onPanStart: (d) => _panStart(d, size),
                                    onPanUpdate: (d) => _panUpdate(d, size),
                                    onPanEnd: (_) => _panEnd(),
                                    onPanCancel: _panEnd,
                                    child: CustomPaint(
                                      key: const Key('airdrop-transfer-scene'),
                                      size: size,
                                      painter: _TransferPainter(
                                        t: t,
                                        reduced: reduced,
                                        target: _target,
                                        release: _release,
                                        drag: _drag,
                                        returnFrom: _returnFrom,
                                        settle: _settle.value,
                                        tilt: _tilt,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        Text(
                          status,
                          key: const Key('airdrop-transfer-status'),
                          style: TextStyle(
                            color: delivered
                                ? const Color(0xFF9FF4CC)
                                : Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          delivered
                              ? '$name saved Alpine light'
                              : sending
                              ? 'Alpine light · $percent%'
                              : 'Drag the photo onto someone nearby',
                          style: const TextStyle(
                            color: Color(0xFF92A9BF),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Semantics(
                          label: delivered
                              ? 'Replay photo transfer'
                              : 'Send photo to $name',
                          value: status,
                          button: true,
                          child: ExcludeSemantics(
                            child: FilledButton.icon(
                              key: const Key('airdrop-transfer-button'),
                              onPressed: _send,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFBDEBFF),
                                foregroundColor: const Color(0xFF092537),
                                minimumSize: const Size(double.infinity, 52),
                              ),
                              icon: Icon(
                                delivered
                                    ? Icons.replay_rounded
                                    : Icons.arrow_upward_rounded,
                                size: 18,
                              ),
                              label: Text(
                                delivered ? 'Send again' : 'Send to $name',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          reduced
                              ? 'SIMULATED TRANSFER · REDUCED MOTION'
                              : 'SIMULATED TRANSFER · NO CONNECTION NEEDED',
                          style: const TextStyle(
                            fontSize: 8,
                            letterSpacing: 1.4,
                            color: Color(0xFF667F96),
                          ),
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
    ),
  );
}

class _Person {
  const _Person(this.name, this.position, this.colors);
  final String name;
  final Offset position;
  final List<Color> colors;
}

/// Shared stage geometry so gestures and painting agree on where things are.
abstract final class _Stage {
  static const width = 340.0;
  static const height = 440.0;
  static const home = Offset(170, 330);
  static const cardSize = Size(116, 144);
  static const defaultTarget = 2;
  static const people = [
    _Person('Leo', Offset(62, 150), [Color(0xFFFFA37A), Color(0xFFFF5E7E)]),
    _Person('Sam', Offset(170, 78), [Color(0xFF7CF0C5), Color(0xFF22A99B)]),
    _Person('Maya', Offset(278, 150), [Color(0xFFBFA2FF), Color(0xFF6474FF)]),
  ];

  static double scaleFor(Size size) =>
      math.min(size.width / width, size.height / height);

  static Offset originFor(Size size) {
    final scale = scaleFor(size);
    return Offset(
      (size.width - width * scale) / 2,
      (size.height - height * scale) / 2,
    );
  }

  static Offset toStage(Offset local, Size size) =>
      (local - originFor(size)) / scaleFor(size);

  static Rect cardRect(Offset center) => Rect.fromCenter(
    center: center,
    width: cardSize.width,
    height: cardSize.height,
  );

  /// Where the scripted finger lets go: just short of the friend.
  static Offset releaseFor(int index) {
    final avatar = people[index].position;
    final toward = home - avatar;
    return avatar + toward / toward.distance * 62;
  }

  /// A curved, hand-like drag path from the resting card to a friend.
  static Offset pathPoint(double p, int index) {
    final end = releaseFor(index);
    final control = Offset(end.dx + (end.dx - home.dx) * .35, home.dy - 30);
    final u = 1 - p;
    return home * (u * u) + control * (2 * u * p) + end * (p * p);
  }

  static Offset cardCenter(double t, int target, Offset? release) {
    double range(double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
    if (t < _liftT) return home;
    if (t < _dropT) {
      return pathPoint(
        Curves.easeInOutCubic.transform(range(_liftT, _dropT)),
        target,
      );
    }
    if (t < _absorbedT) {
      return Offset.lerp(
        release ?? releaseFor(target),
        people[target].position,
        Curves.easeInCubic.transform(range(_dropT, 2.85)),
      )!;
    }
    final rise = Curves.easeOutCubic.transform(range(7.1, 8));
    return home + Offset(0, 150 * (1 - rise));
  }

  static int? hitPerson(Offset cardCenter) {
    int? best;
    var bestDistance = 74.0;
    for (var i = 0; i < people.length; i++) {
      final distance = (people[i].position - cardCenter).distance;
      if (distance < bestDistance) {
        best = i;
        bestDistance = distance;
      }
    }
    return best;
  }
}

class _TransferPainter extends CustomPainter {
  _TransferPainter({
    required this.t,
    required this.reduced,
    required this.target,
    this.release,
    this.drag,
    this.returnFrom,
    this.settle = 0,
    this.tilt = 0,
  });
  final double t;
  final bool reduced;
  final int target;
  final Offset? release;
  final Offset? drag;
  final Offset? returnFrom;
  final double settle;
  final double tilt;

  static const mint = Color(0xFF9FF4CC);
  static const cyan = Color(0xFF83DFFF);
  static const heart = Color(0xFFFF5E8A);

  double range(double start, double end) =>
      ((t - start) / (end - start)).clamp(0.0, 1.0);
  static double bump(double p) => math.sin(math.pi * p);

  bool get held => drag != null || returnFrom != null;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    final origin = _Stage.originFor(size);
    final scale = _Stage.scaleFor(size);
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);

    final exit = held ? 0.0 : Curves.easeIn.transform(range(_exitT, 7.6));
    final sending = !held && t >= _dropT && t < 7.6;
    final progress = Curves.easeInOutSine.transform(
      range(_absorbedT, _deliveredT),
    );

    // Card pose.
    Offset center;
    var cardScale = 1.0;
    var opacity = 1.0;
    var roundness = 0.0;
    var rotation = 0.0;
    var lift = 0.0;
    var press = 0.0;
    if (drag != null) {
      center = drag!;
      lift = 1;
      rotation = tilt;
    } else if (returnFrom != null) {
      center = Offset.lerp(
        returnFrom,
        _Stage.home,
        Curves.elasticOut.transform(settle),
      )!;
      lift = 1 - Curves.easeOut.transform(settle);
    } else {
      center = _Stage.cardCenter(t, target, release);
      if (t < _dropT) {
        press = bump(range(.95, 1.2));
        lift = Curves.easeOut.transform(range(1.05, 1.4));
        final direction = (_Stage.releaseFor(target).dx - _Stage.home.dx).sign;
        rotation = .14 * bump(range(_liftT, _dropT)) * direction;
      } else if (t < _absorbedT) {
        final absorb = Curves.easeInCubic.transform(range(_dropT, 2.85));
        lift = 1;
        cardScale = .8 - .64 * absorb;
        roundness = absorb;
        opacity = 1 - range(2.7, 2.88);
      } else {
        final rise = Curves.easeOutCubic.transform(range(7.1, 8));
        opacity = rise;
        cardScale = .92 + .08 * rise;
      }
    }

    // Each friend is pulled toward the card as it gets close.
    final magnets = List<double>.filled(_Stage.people.length, 0);
    if (drag != null || (!held && t >= _liftT && t < _dropT)) {
      for (var i = 0; i < magnets.length; i++) {
        final distance = (_Stage.people[i].position - center).distance;
        magnets[i] = Curves.easeOut.transform(
          (1 - (distance - 50) / 120).clamp(0.0, 1.0),
        );
      }
    }
    final pull = magnets.reduce(math.max);
    var focus = -1;
    if (sending) {
      focus = target;
    } else if (pull > 0) {
      focus = magnets.indexOf(pull);
    }
    if (drag != null || (!held && t < _dropT)) {
      cardScale *= 1 - .06 * press + .05 * lift - .24 * pull;
    }

    _ambient(canvas);
    if (!held && !reduced) _radar(canvas, 1 - range(1.1, 1.5));

    for (var i = 0; i < _Stage.people.length; i++) {
      _person(
        canvas,
        i,
        focus: i == focus ? (sending ? 1.0 : magnets[i]) : 0,
        dim: focus >= 0 && i != focus ? (sending ? .65 : .5 * pull) : 0,
        lift: t < _dropT || held ? lift : 0,
        exit: exit,
        progress: progress,
      );
    }

    if (sending) _delivery(canvas, progress, exit);

    if (opacity > 0) {
      _card(
        canvas,
        center,
        cardScale,
        roundness,
        opacity,
        rotation,
        lift,
        focus >= 0
            ? Color.lerp(
                const Color(0xFF35566A),
                _Stage.people[focus].colors.first,
                sending ? 1 : pull,
              )!
            : const Color(0xFF35566A),
      );
    }

    if (!held && !reduced && t < 2.6) _finger(canvas, center, cardScale, press);
    canvas.restore();
  }

  void _ambient(Canvas canvas) {
    const glowCenter = Offset(170, 200);
    canvas.drawCircle(
      glowCenter,
      200,
      Paint()
        ..shader = RadialGradient(
          colors: [cyan.withValues(alpha: .07), cyan.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: 200)),
    );
  }

  void _radar(Canvas canvas, double strength) {
    if (strength <= 0) return;
    for (var j = 0; j < 3; j++) {
      final phase = (t / 1.4 + j / 3) % 1;
      canvas.drawCircle(
        _Stage.home,
        84 + 90 * phase,
        Paint()
          ..color = cyan.withValues(alpha: .16 * (1 - phase) * strength)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  void _person(
    Canvas canvas,
    int index, {
    required double focus,
    required double dim,
    required double lift,
    required double exit,
    required double progress,
  }) {
    final person = _Stage.people[index];
    final p = person.position;
    final appear = reduced || held
        ? 1.0
        : Curves.elasticOut.transform(
            range(.1 + index * .14, .8 + index * .14),
          );
    final alpha = (1 - dim) * (1 - exit) * appear.clamp(0.0, 1.0);
    if (appear <= 0 || alpha <= 0) return;
    final isTarget = index == target && !held;
    final squash = isTarget && !reduced
        ? .16 * bump(range(2.8, 3.25)) + .14 * bump(range(_deliveredT, 5.0))
        : 0.0;
    final radius = 30 * appear * (1 + .1 * focus + squash) * (1 - .3 * exit);

    // Faint drop zones invite the drag while the photo is lifted.
    if (lift > 0 && focus == 0) {
      canvas.drawCircle(
        p,
        40,
        Paint()
          ..color = Colors.white.withValues(alpha: .16 * lift * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
    if (focus > 0) {
      canvas.drawCircle(
        p,
        radius + 14,
        Paint()
          ..color = person.colors.first.withValues(alpha: .42 * focus * alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
      if (!(isTarget && t >= _dropT)) {
        canvas.drawCircle(
          p,
          radius + 8 + 2.5 * math.sin(t * 14),
          Paint()
            ..color = Colors.white.withValues(alpha: .6 * focus * alpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
    }
    final body = Rect.fromCircle(center: p, radius: radius);
    canvas.drawCircle(
      p,
      radius,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            for (final color in person.colors) color.withValues(alpha: alpha),
          ],
        ).createShader(body),
    );
    _label(
      canvas,
      person.name[0],
      p,
      20 * appear,
      Colors.white.withValues(alpha: alpha),
      weight: FontWeight.w700,
    );
    final counting = isTarget && t >= _absorbedT && t < _deliveredT;
    _label(
      canvas,
      counting ? '${(progress * 100).round()}%' : person.name,
      p + const Offset(0, 60),
      12,
      (counting ? Colors.white : const Color(0xFFB7C6D6)).withValues(
        alpha: alpha,
      ),
    );
  }

  void _delivery(Canvas canvas, double progress, double exit) {
    final person = _Stage.people[target];
    final p = person.position;
    const ringRadius = 42.0;
    final fade = 1 - exit;

    if (t >= _absorbedT && t < _deliveredT) {
      canvas.drawCircle(
        p,
        ringRadius,
        Paint()
          ..color = Colors.white.withValues(alpha: .1)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5,
      );
      final sweep = 2 * math.pi * progress;
      canvas.drawArc(
        Rect.fromCircle(center: p, radius: ringRadius),
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..color = person.colors.first
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3.5,
      );
      final angle = -math.pi / 2 + sweep;
      final head = p + Offset(math.cos(angle), math.sin(angle)) * ringRadius;
      canvas.drawCircle(
        head,
        9,
        Paint()
          ..color = Colors.white.withValues(alpha: .45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(head, 3.2, Paint()..color = Colors.white);
      if (!reduced) {
        for (var j = 0; j < 5; j++) {
          final orbit = t * 4 + j * 2 * math.pi / 5;
          canvas.drawCircle(
            p +
                Offset(math.cos(orbit), math.sin(orbit)) *
                    (52 + 3 * math.sin(t * 9 + j)),
            1.6,
            Paint()..color = person.colors[j % 2].withValues(alpha: .7),
          );
        }
      }
    }
    if (t < _deliveredT) return;

    canvas.drawCircle(
      p,
      ringRadius,
      Paint()
        ..color = mint.withValues(alpha: .9 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
    if (!reduced) {
      final flash = range(_deliveredT, 5.4);
      if (flash < 1) {
        canvas.drawCircle(
          p,
          ringRadius + 34 * Curves.easeOut.transform(flash),
          Paint()
            ..color = mint.withValues(alpha: .8 * (1 - flash))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
      final burst = range(4.62, 5.5);
      if (burst > 0 && burst < 1) {
        final travel = Curves.easeOutCubic.transform(burst);
        final colors = [mint, ...person.colors, Colors.white];
        for (var j = 0; j < 18; j++) {
          final angle = j * 2 * math.pi / 18 + .2 * (j % 3);
          final distance = 34 + (58 + 16 * (j % 4)) * travel;
          canvas.drawCircle(
            p + Offset(math.cos(angle), math.sin(angle)) * distance,
            (j.isEven ? 3.4 : 2.2) * (1 - burst),
            Paint()..color = colors[j % colors.length],
          );
        }
      }
    }

    // Sent badge with a check that draws itself in.
    final badgeScale = reduced
        ? 1.0
        : Curves.easeOutBack.transform(range(4.62, 4.95));
    final badge = p + const Offset(25, 25);
    canvas.drawCircle(
      badge,
      12 * badgeScale,
      Paint()..color = const Color(0xFF080D18).withValues(alpha: fade),
    );
    canvas.drawCircle(
      badge,
      10 * badgeScale,
      Paint()..color = mint.withValues(alpha: fade),
    );
    final check = Path()
      ..moveTo(badge.dx - 4.5, badge.dy + .2)
      ..lineTo(badge.dx - 1.2, badge.dy + 3.4)
      ..lineTo(badge.dx + 4.8, badge.dy - 3.4);
    final drawn = reduced ? 1.0 : range(4.75, 5.05);
    for (final metric in check.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * drawn),
        Paint()
          ..color = const Color(0xFF0B3A2A).withValues(alpha: fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    if (reduced) return;
    // The friend reacts: a few hearts float up.
    for (var j = 0; j < 3; j++) {
      final q = range(5.3 + j * .22, 6.5 + j * .22);
      if (q <= 0 || q >= 1) continue;
      final rise = Curves.easeOut.transform(q);
      final pop = Curves.elasticOut.transform((q / .3).clamp(0.0, 1.0));
      final position =
          p +
          Offset(
            (j - 1) * 13 + 7 * math.sin(q * math.pi * 2 + j),
            -40 - 76 * rise,
          );
      _heart(
        canvas,
        position,
        (j == 1 ? 10.5 : 8) * pop,
        heart.withValues(alpha: (1 - ((q - .6) / .4).clamp(0.0, 1.0)) * fade),
      );
    }
  }

  void _card(
    Canvas canvas,
    Offset center,
    double scale,
    double roundness,
    double opacity,
    double rotation,
    double lift,
    Color edge,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.scale(scale);
    final width = _Stage.cardSize.width;
    final height = lerpDouble(_Stage.cardSize.height, width, roundness)!;
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: width,
      height: height,
    );
    final radius = Radius.circular(lerpDouble(16, width / 2, roundness)!);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.shift(Offset(0, 10 + 14 * lift)), radius),
      Paint()
        ..color = Colors.black.withValues(alpha: (.45 + .15 * lift) * opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 14 + 12 * lift),
    );
    canvas.saveLayer(
      rect.inflate(3),
      Paint()..color = Colors.white.withValues(alpha: opacity),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.inflate(2.5),
        radius + const Radius.circular(2.5),
      ),
      Paint()..color = edge,
    );
    canvas.clipRRect(RRect.fromRectAndRadius(rect, radius));
    _photo(canvas, rect);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: .16 + .1 * lift),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0, .45],
        ).createShader(rect),
    );
    canvas.restore();
    canvas.restore();
  }

  void _photo(Canvas canvas, Rect rect) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2D5680), Color(0xFF83CDE0), Color(0xFFFFCF9C)],
        ).createShader(rect),
    );
    canvas.drawCircle(
      Offset(rect.left + rect.width * .73, rect.top + rect.height * .27),
      rect.width * .12,
      Paint()..color = const Color(0xFFFFE7BE),
    );
    for (var i = 0; i < 3; i++) {
      final y = rect.top + rect.height * (.68 + i * .11);
      final mountain = Path()
        ..moveTo(rect.left - 10, rect.bottom)
        ..lineTo(rect.left - 10, y)
        ..lineTo(
          rect.left + rect.width * .32,
          y - rect.height * (.27 - i * .035),
        )
        ..lineTo(rect.left + rect.width * .52, y - 8)
        ..lineTo(rect.left + rect.width * .78, y - rect.height * .2)
        ..lineTo(rect.right + 10, y + 8)
        ..lineTo(rect.right + 10, rect.bottom)
        ..close();
      canvas.drawPath(
        mountain,
        Paint()
          ..color = [
            const Color(0xFF698BA4),
            const Color(0xFF365B75),
            const Color(0xFF15384E),
          ][i],
      );
    }
  }

  // The scripted finger that demonstrates the drag in the loop.
  void _finger(Canvas canvas, Offset center, double scale, double press) {
    final visible = range(.8, .95) * (1 - range(2.35, 2.55));
    if (visible <= 0) return;
    final release = range(2.35, 2.55);
    final tip = center + Offset(14, 34) * scale;
    final radius = 17 - 3 * press + 10 * release;
    final tap = range(.95, 1.45);
    if (tap > 0 && tap < 1) {
      canvas.drawCircle(
        tip,
        17 + 22 * Curves.easeOut.transform(tap),
        Paint()
          ..color = Colors.white.withValues(alpha: .4 * (1 - tap))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    canvas.drawCircle(
      tip,
      radius,
      Paint()..color = Colors.white.withValues(alpha: .24 * visible),
    );
    canvas.drawCircle(
      tip,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: .6 * visible)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _heart(Canvas canvas, Offset c, double s, Color color) {
    if (s <= 0) return;
    final path = Path()
      ..moveTo(c.dx, c.dy + s * .8)
      ..cubicTo(
        c.dx - s * 1.3,
        c.dy - s * .1,
        c.dx - s * .75,
        c.dy - s * 1.05,
        c.dx,
        c.dy - s * .45,
      )
      ..cubicTo(
        c.dx + s * .75,
        c.dy - s * 1.05,
        c.dx + s * 1.3,
        c.dy - s * .1,
        c.dx,
        c.dy + s * .8,
      )
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: color.a * .5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  void _label(
    Canvas canvas,
    String text,
    Offset center,
    double fontSize,
    Color color, {
    FontWeight weight = FontWeight.w500,
  }) {
    if (fontSize <= 0) return;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: fontSize,
          color: color,
          fontWeight: weight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(_TransferPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.reduced != reduced ||
      oldDelegate.target != target ||
      oldDelegate.release != release ||
      oldDelegate.drag != drag ||
      oldDelegate.returnFrom != returnFrom ||
      oldDelegate.settle != settle ||
      oldDelegate.tilt != tilt;
}
