import 'package:flutter/material.dart';

void main() => runApp(const ScrambleTextApp());

class ScrambleTextApp extends StatelessWidget {
  const ScrambleTextApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF05080F),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const ScrambleTextDemo(),
    );
  }
}

const scrambleLoopSeconds = 8.0;
const scrambleWidth = 11;
const scrambleGlyphs = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789#%&@\$*+=/<>?!';
const scrambleBeats = [
  (start: 0.2, word: 'LOADING'),
  (start: 2.4, word: 'DECRYPTING'),
  (start: 4.6, word: '@aftaab.dev'),
  (start: 7.2, word: null),
];

const _accent = Color(0xFF8FD3FF);
const _ink = Color(0xFFEAF6FF);
const _guessesPerSecond = 22;
const _sweep = 0.03;
const _firstLock = 0.45;
const _lockStep = 0.07;
const _flashSeconds = 0.3;

int _hash(int a, int b) {
  var h = a * 374761393 + b * 668265263;
  h = (h ^ (h >> 13)) * 1274126177;
  return (h ^ (h >> 16)) & 0x7fffffff;
}

String _padded(String word) {
  final left = (scrambleWidth - word.length) ~/ 2;
  return word.padLeft(word.length + left).padRight(scrambleWidth);
}

String _glyph(int cell, double t) {
  final tick = (t * _guessesPerSecond).floor();
  return scrambleGlyphs[_hash(cell, tick) % scrambleGlyphs.length];
}

double scrambleLockTime(int beat, int cell) =>
    scrambleBeats[beat].start +
    _firstLock +
    cell * _lockStep +
    _hash(beat, cell) % 100 / 100 * 0.05;

@immutable
class ScrambleCell {
  const ScrambleCell(this.char, {required this.locked, required this.flash});

  final String char;
  final bool locked;
  final double flash;
}

ScrambleCell scrambleCellAt(double t, int cell, {bool still = false}) {
  final beat = scrambleBeats.lastIndexWhere((b) => b.start <= t);
  final current = beat < 0 ? scrambleBeats.length - 1 : beat;
  final word = scrambleBeats[current].word;
  final previous = scrambleBeats[(current - 1) % scrambleBeats.length].word;

  if (still) {
    final shown = beat < 0 ? null : word;
    final char = shown == null ? ' ' : _padded(shown)[cell];
    return ScrambleCell(char, locked: shown != null, flash: 0);
  }
  if (beat < 0) {
    return ScrambleCell(_glyph(cell, t), locked: false, flash: 0);
  }

  final unlock = scrambleBeats[current].start + cell * _sweep;
  if (t < unlock && previous != null) {
    return ScrambleCell(_padded(previous)[cell], locked: true, flash: 0);
  }
  if (word == null) {
    return ScrambleCell(_glyph(cell, t), locked: false, flash: 0);
  }
  final lock = scrambleLockTime(current, cell);
  if (t < lock) {
    return ScrambleCell(_glyph(cell, t), locked: false, flash: 0);
  }
  final flash = (1 - (t - lock) / _flashSeconds).clamp(0.0, 1.0);
  return ScrambleCell(_padded(word)[cell], locked: true, flash: flash);
}

List<ScrambleCell> scrambleCellsAt(double t, {bool still = false}) => [
  for (var i = 0; i < scrambleWidth; i++) scrambleCellAt(t, i, still: still),
];

String scrambleTextAt(double t, {bool still = false}) =>
    scrambleCellsAt(t, still: still).map((c) => c.char).join();

String scrambleStatusAt(double t) {
  final beat = scrambleBeats.lastIndexWhere((b) => b.start <= t);
  if (beat < 0 || scrambleBeats[beat].word == null) return 'NO SIGNAL';
  final cells = scrambleCellsAt(t);
  return cells.every((c) => c.locked) ? 'LOCKED' : 'DECODING';
}

class ScrambleTextDemo extends StatefulWidget {
  const ScrambleTextDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<ScrambleTextDemo> createState() => _ScrambleTextDemoState();
}

class _ScrambleTextDemoState extends State<ScrambleTextDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cycle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 8000),
  );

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

  void _restart() {
    if (widget.autoPlay) {
      _cycle
        ..value = 0
        ..repeat();
    } else {
      _cycle.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Scaffold(
      body: AnimatedBuilder(
        animation: _cycle,
        builder: (context, _) {
          final t = _cycle.value * scrambleLoopSeconds;
          final cells = scrambleCellsAt(t, still: reduced);
          final status = scrambleStatusAt(t);
          final beat = scrambleBeats.lastIndexWhere((b) => b.start <= t);
          final word = beat < 0 ? null : scrambleBeats[beat].word;
          return Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, 0.05),
                    radius: 1.0,
                    colors: [Color(0xFF0E1B2E), Color(0xFF04070D)],
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 44, 24, 32),
                  child: Column(
                    children: [
                      const Text(
                        'MOTION / 027',
                        style: TextStyle(
                          color: _accent,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.8,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'SIGNAL\nFROM NOISE.',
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
                        "Every letter guesses until it's right.",
                        style: TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                      const Spacer(),
                      Semantics(
                        label: 'Scrambled text',
                        value: status == 'LOCKED' ? word : status,
                        excludeSemantics: true,
                        child: GestureDetector(
                          key: const Key('scramble-scene'),
                          behavior: HitTestBehavior.opaque,
                          onTap: _restart,
                          child: Column(
                            children: [
                              FittedBox(
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      for (final cell in cells) _span(cell),
                                    ],
                                  ),
                                  key: const Key('scramble-word'),
                                  style: const TextStyle(
                                    fontFamily: 'Menlo',
                                    fontFamilyFallback: [
                                      'Courier',
                                      'monospace',
                                    ],
                                    fontSize: 52,
                                    fontWeight: FontWeight.w700,
                                    height: 1,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (final cell in cells)
                                    Container(
                                      width: 22,
                                      height: 3,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(2),
                                        color: cell.locked
                                            ? Color.lerp(
                                                _accent.withValues(alpha: 0.7),
                                                Colors.white,
                                                cell.flash,
                                              )
                                            : Colors.white.withValues(
                                                alpha: 0.1,
                                              ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        status,
                        key: const Key('scramble-status'),
                        style: TextStyle(
                          color: status == 'LOCKED' ? _accent : Colors.white38,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 3.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        beat < 0 || word == null ? '– / 3' : '${beat + 1} / 3',
                        key: const Key('scramble-step'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'HASH  ·  STAGGER  ·  LOCK',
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
          );
        },
      ),
    );
  }

  TextSpan _span(ScrambleCell cell) {
    if (!cell.locked) {
      return TextSpan(
        text: cell.char,
        style: TextStyle(color: _accent.withValues(alpha: 0.45)),
      );
    }
    return TextSpan(
      text: cell.char,
      style: TextStyle(
        color: Color.lerp(_ink, Colors.white, cell.flash),
        shadows: [
          Shadow(
            color: _accent.withValues(alpha: 0.9 * cell.flash),
            blurRadius: 18,
          ),
        ],
      ),
    );
  }
}
