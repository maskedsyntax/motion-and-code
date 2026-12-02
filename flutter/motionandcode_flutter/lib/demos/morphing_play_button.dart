import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const MorphingPlayButtonApp());

class MorphingPlayButtonApp extends StatelessWidget {
  const MorphingPlayButtonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0C05),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const MorphingPlayButtonDemo(),
    );
  }
}

/// The glyph the button shows. Each one names the action a tap takes next.
enum PlayGlyph { play, pause, stop, rewind }

// Timeline beats, in seconds of the eight-second loop: when each glyph lands.
const _loop = 8.0;
const _pauseT = 1.2; // tap: playback starts, the button offers Pause
const _stopT = 3.2; // tap: paused, the button offers Stop
const _rewindT = 4.6; // tap: stopped, the button offers Rewind
const _playT = 6.0; // tap: rewound to the start, back to Play
const _morph = 0.42; // seconds each shape change takes
const _beats = [_pauseT, _stopT, _rewindT, _playT];
const _glyphs = [
  PlayGlyph.pause,
  PlayGlyph.stop,
  PlayGlyph.rewind,
  PlayGlyph.play,
];
const _trackSeconds = 214; // 3:34

double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0, 1);
double _bump(double t, double a, double b) => math.sin(_seg(t, a, b) * math.pi);

/// Which glyph is showing at [t], the one before it, and how far the morph
/// between them has got.
({PlayGlyph from, PlayGlyph to, double morph}) glyphAt(double t) {
  var index = -1;
  for (var i = 0; i < _beats.length; i++) {
    if (t >= _beats[i]) index = i;
  }
  if (index < 0) {
    return (from: PlayGlyph.play, to: PlayGlyph.play, morph: 1);
  }
  final from = index == 0 ? PlayGlyph.play : _glyphs[index - 1];
  return (
    from: from,
    to: _glyphs[index],
    morph: _seg(t, _beats[index], _beats[index] + _morph),
  );
}

/// Track position, 0–1: plays while Pause is offered, holds through Stop,
/// then winds back to zero.
double progressAt(double t) {
  const played = 0.58;
  if (t < _pauseT) return 0;
  if (t < _stopT) return played * _seg(t, _pauseT, _stopT);
  if (t < _rewindT) return played;
  return played *
      (1 - Curves.easeInOutCubic.transform(_seg(t, _rewindT, _playT - 0.15)));
}

class MorphingPlayButtonDemo extends StatefulWidget {
  const MorphingPlayButtonDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<MorphingPlayButtonDemo> createState() => _MorphingPlayButtonDemoState();
}

class _MorphingPlayButtonDemoState extends State<MorphingPlayButtonDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cycle =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 8000),
        )
        ..addListener(() => setState(() {}))
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed && _cycle.value == 1) {
            if (widget.autoPlay) {
              _cycle.repeat();
            } else {
              _cycle.value = 0;
            }
          }
        });

  double get _t => _cycle.value * _loop;

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay) _cycle.repeat();
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  /// A tap jumps to the next beat, wherever the loop happens to be.
  void _tap() {
    final t = _t;
    // Past the last beat, the next tap starts the loop over at Pause.
    final next = _beats.firstWhere(
      (beat) => beat > t + 0.05,
      orElse: () => _pauseT,
    );
    _cycle.value = next / _loop;
    if (widget.autoPlay) {
      _cycle.forward();
    } else {
      // Play the beat out, then wait for the next tap.
      final rest = _beats.firstWhere((b) => b > next, orElse: () => _loop);
      _cycle.animateTo((rest - 0.1) / _loop);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final t = _t;
    final glyph = glyphAt(t);
    final progress = progressAt(t);
    final playing = t >= _pauseT && t < _stopT;
    final position = (progress * _trackSeconds).round();
    final label = switch (glyph.to) {
      PlayGlyph.play => 'PLAY',
      PlayGlyph.pause => 'PAUSE',
      PlayGlyph.stop => 'STOP',
      PlayGlyph.rewind => 'REWIND',
    };
    final state = t < _pauseT || t >= _playT
        ? 'READY'
        : playing
        ? 'NOW PLAYING'
        : t < _rewindT
        ? 'PAUSED'
        : 'REWINDING';

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, 0.1),
                radius: 1.05,
                colors: [Color(0xFF222B0A), Color(0xFF080904)],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 44, 24, 32),
              child: Column(
                children: [
                  const Text(
                    'MOTION / 024',
                    style: TextStyle(
                      color: Color(0xFFC8FF52),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.8,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'ONE BUTTON.\nFOUR MOVES.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      height: 0.88,
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Play. Pause. Stop. Rewind.',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                  const Spacer(),
                  Text(
                    state,
                    key: const Key('play-state'),
                    style: TextStyle(
                      color: playing
                          ? const Color(0xFFC8FF52)
                          : Colors.white.withValues(alpha: 0.45),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3.1,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Semantics(
                    button: true,
                    label: label,
                    value: '${_clock(position)} of ${_clock(_trackSeconds)}',
                    child: GestureDetector(
                      key: const Key('morph-play-button'),
                      behavior: HitTestBehavior.opaque,
                      onTap: _tap,
                      child: CustomPaint(
                        key: const Key('morph-play-scene'),
                        size: const Size(290, 290),
                        painter: _MorphPainter(
                          t: t,
                          from: glyph.from,
                          to: glyph.to,
                          morph: reduced
                              ? (glyph.morph < 1 ? 0 : 1)
                              : glyph.morph,
                          progress: progress,
                          playing: playing,
                          reduced: reduced,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '${_clock(position)}  /  ${_clock(_trackSeconds)}',
                    key: const Key('play-clock'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    label,
                    key: const Key('play-label'),
                    style: const TextStyle(
                      color: Colors.white30,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3.1,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'TAP TO MORPH',
                    style: TextStyle(
                      color: Colors.white30,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.8,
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

  static String _clock(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// Every glyph is two quads (top-left, top-right, bottom-right, bottom-left),
/// so any glyph can morph into any other point by point.
const Map<PlayGlyph, List<List<Offset>>> _shapes = {
  PlayGlyph.play: [
    [Offset(-12, -17), Offset(3, -8.5), Offset(3, 8.5), Offset(-12, 17)],
    [Offset(3, -8.5), Offset(18, 0), Offset(18, 0), Offset(3, 8.5)],
  ],
  PlayGlyph.pause: [
    [Offset(-14, -17), Offset(-4, -17), Offset(-4, 17), Offset(-14, 17)],
    [Offset(4, -17), Offset(14, -17), Offset(14, 17), Offset(4, 17)],
  ],
  PlayGlyph.stop: [
    [Offset(-15, -15), Offset(0, -15), Offset(0, 15), Offset(-15, 15)],
    [Offset(0, -15), Offset(15, -15), Offset(15, 15), Offset(0, 15)],
  ],
  PlayGlyph.rewind: [
    [Offset(-19, 0), Offset(-1, -13), Offset(-1, 13), Offset(-19, 0)],
    [Offset(1, 0), Offset(19, -13), Offset(19, 13), Offset(1, 0)],
  ],
};

class _MorphPainter extends CustomPainter {
  const _MorphPainter({
    required this.t,
    required this.from,
    required this.to,
    required this.morph,
    required this.progress,
    required this.playing,
    required this.reduced,
  });

  final double t;
  final PlayGlyph from;
  final PlayGlyph to;
  final double morph;
  final double progress;
  final bool playing;
  final bool reduced;

  static const _lime = Color(0xFFC8FF52);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    _paintRing(canvas, c);
    if (!reduced) _paintEqualizer(canvas, c);
    _paintButton(canvas, c);
  }

  void _paintRing(Canvas canvas, Offset c) {
    const radius = 128.0;
    final rect = Rect.fromCircle(center: c, radius: radius);
    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = Colors.white.withValues(alpha: 0.08),
    );
    if (progress <= 0.001) return;
    final rewinding = t >= _rewindT && t < _playT;
    final paused = t >= _stopT && t < _rewindT;
    final sweep = progress * math.pi * 2;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = _lime.withValues(alpha: paused ? 0.45 : 1),
    );
    final head = c + Offset.fromDirection(-math.pi / 2 + sweep, radius);
    canvas.drawCircle(
      head,
      rewinding ? 9 : 7,
      Paint()
        ..color = _lime
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(head, 5, Paint()..color = Colors.white);

    // Chevrons racing backwards round the ring while it rewinds.
    if (rewinding && !reduced) {
      final fade = _bump(t, _rewindT, _playT - 0.1);
      for (var i = 0; i < 3; i++) {
        final angle = -math.pi / 2 + sweep + 0.22 + i * 0.16;
        final p = c + Offset.fromDirection(angle, radius);
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(angle);
        final chevron = Path()
          ..moveTo(-5, -5)
          ..lineTo(0, 0)
          ..lineTo(5, -5);
        canvas.drawPath(
          chevron,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..color = _lime.withValues(alpha: fade * (0.9 - i * 0.25)),
        );
        canvas.restore();
      }
    }
  }

  void _paintEqualizer(Canvas canvas, Offset c) {
    final level =
        _seg(t, _pauseT, _pauseT + 0.35) - _seg(t, _stopT, _stopT + 0.3);
    if (level <= 0) return;
    const count = 28;
    for (var i = 0; i < count; i++) {
      final angle = -math.pi / 2 + i * math.pi * 2 / count;
      final wave =
          0.5 + 0.5 * math.sin(t * 9 + i * 1.7) * math.cos(t * 5.3 + i * 0.9);
      final length = (5 + wave * 16) * level;
      final start = c + Offset.fromDirection(angle, 104);
      final end = c + Offset.fromDirection(angle, 104 - length);
      canvas.drawLine(
        start,
        end,
        Paint()
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..color = _lime.withValues(alpha: 0.35 + 0.4 * wave),
      );
    }
  }

  void _paintButton(Canvas canvas, Offset c) {
    // Squash on every beat, then the glyph overshoots into its new shape.
    var press = 0.0;
    if (!reduced) {
      for (final beat in _beats) {
        press = math.max(press, _bump(t, beat - 0.12, beat + 0.12));
      }
    }
    final breathe = playing && !reduced ? math.sin(t * 6) * 0.012 : 0.0;
    final scale = 1 - press * 0.08 + breathe;
    const radius = 74.0;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(scale);
    canvas.drawCircle(
      Offset.zero,
      radius + 18,
      Paint()
        ..color = _lime.withValues(alpha: playing ? 0.22 : 0.1)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE2FF8F), Color(0xFF9BE01E)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius)),
    );
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.5),
    );

    final m = reduced ? morph : Curves.easeOutBack.transform(morph);
    final glyphScale = 1.55 * (1 - 0.18 * math.sin(morph * math.pi));
    canvas.scale(glyphScale);
    final ink = Paint()
      ..color = const Color(0xFF13180A)
      ..strokeWidth = 3.4
      ..strokeJoin = StrokeJoin.round;
    for (var q = 0; q < 2; q++) {
      final a = _shapes[from]![q];
      final b = _shapes[to]![q];
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final p = Offset.lerp(a[i], b[i], m)!;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, ink..style = PaintingStyle.fill);
      canvas.drawPath(path, ink..style = PaintingStyle.stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MorphPainter oldDelegate) =>
      t != oldDelegate.t ||
      morph != oldDelegate.morph ||
      reduced != oldDelegate.reduced;
}
