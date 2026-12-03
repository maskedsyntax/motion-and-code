import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const YearInSoundApp());

class YearInSoundApp extends StatelessWidget {
  const YearInSoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const YearInSoundDemo(),
    );
  }
}

const wrapCards = 6;
const wrapCardSeconds = 2.5;
const wrapLoopSeconds = wrapCards * wrapCardSeconds;
const wrapRevealSeconds = 0.5;
const wrapMinutes = 48213;
const wrapPlays = 214;

const wrapArtists = [
  'Velvet Static',
  'Mara Lune',
  'Glass Harbor',
  'Kiko Tides',
  'June North',
];
const wrapSongs = [
  'Midnight Arcade',
  'Paper Satellites',
  'Slow Bloom',
  'Neon Rain',
  'Gold Hour',
];
const wrapGenres = [
  ('Bedroom Pop', 1.0),
  ('Alt R&B', 0.74),
  ('Synthwave', 0.58),
  ('Lo-fi', 0.43),
  ('Indie Folk', 0.31),
];

const _violet = Color(0xFF2B1A63);
const _lime = Color(0xFFC6F432);
const _pink = Color(0xFFFF4F9A);
const _teal = Color(0xFF0F3D3A);
const _amber = Color(0xFFFFB23E);
const _night = Color(0xFF121016);
const _coral = Color(0xFFFF7A59);
const _cream = Color(0xFFF3E8D8);
const _ink = Color(0xFF16120F);

const _backgrounds = [_violet, _lime, _pink, _teal, _night, _cream];
const _revealOrigins = [
  Alignment(0.8, -0.7),
  Alignment(-0.9, 0.9),
  Alignment(0.9, 0.2),
  Alignment(-0.6, -0.9),
  Alignment(0, 0.95),
  Alignment(0.9, 0.9),
];

double _seg(double t, double start, double end) =>
    ((t - start) / (end - start)).clamp(0.0, 1.0);

int wrapCardAt(double t) =>
    (t / wrapCardSeconds).floor().clamp(0, wrapCards - 1);

double wrapRevealAt(double t) {
  final local = t - wrapCardAt(t) * wrapCardSeconds;
  return Curves.easeInOutCubic.transform(_seg(local, 0, wrapRevealSeconds));
}

int wrapMinutesAt(double local) =>
    (wrapMinutes * Curves.easeOutExpo.transform(_seg(local, 0.4, 1.7))).round();

int wrapPlaysAt(double local) =>
    (wrapPlays * Curves.easeOutCubic.transform(_seg(local, 1.0, 1.9))).round();

String wrapGrouped(int n) {
  final digits = '$n';
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return out.toString();
}

bool _isLight(int card) => _backgrounds[card].computeLuminance() > 0.4;

TextStyle _type(
  double size,
  Color color, {
  FontWeight weight = FontWeight.w900,
  double? spacing,
  double height = 0.95,
}) => TextStyle(
  fontSize: size,
  color: color,
  fontWeight: weight,
  letterSpacing: spacing ?? -size * 0.045,
  height: height,
);

class YearInSoundDemo extends StatefulWidget {
  const YearInSoundDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<YearInSoundDemo> createState() => _YearInSoundDemoState();
}

class _YearInSoundDemoState extends State<YearInSoundDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cycle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 15000),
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

  void _next() {
    final card = wrapCardAt(_cycle.value * wrapLoopSeconds);
    final next = (card + 1) % wrapCards;
    final start = next * wrapCardSeconds / wrapLoopSeconds;
    if (widget.autoPlay) {
      _cycle
        ..value = start
        ..repeat();
    } else {
      _cycle
        ..value = start
        ..animateTo(start + wrapCardSeconds / wrapLoopSeconds);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Scaffold(
      body: GestureDetector(
        key: const Key('wrap-story'),
        behavior: HitTestBehavior.opaque,
        onTap: _next,
        child: AnimatedBuilder(
          animation: _cycle,
          builder: (context, _) {
            final t = _cycle.value * wrapLoopSeconds;
            final card = wrapCardAt(t);
            final local = t - card * wrapCardSeconds;
            final reveal = reduced ? 1.0 : wrapRevealAt(t);
            final shown = reduced ? wrapCardSeconds : local;
            final previous = (card - 1) % wrapCards;
            return Semantics(
              container: true,
              label: 'Year in sound, card ${card + 1} of $wrapCards',
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (reveal < 1)
                    _WrapCard(card: previous, local: wrapCardSeconds),
                  ClipPath(
                    clipper: _RevealClipper(reveal, _revealOrigins[card]),
                    child: _WrapCard(
                      key: Key('wrap-card-$card'),
                      card: card,
                      local: shown,
                    ),
                  ),
                  _StoryBars(card: card, progress: local / wrapCardSeconds),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RevealClipper extends CustomClipper<Path> {
  const _RevealClipper(this.reveal, this.origin);

  final double reveal;
  final Alignment origin;

  @override
  Path getClip(Size size) {
    if (reveal >= 1) return Path()..addRect(Offset.zero & size);
    final center = origin.alongSize(size);
    final reach = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ].map((corner) => (corner - center).distance).reduce(math.max);
    return Path()
      ..addOval(Rect.fromCircle(center: center, radius: reach * reveal));
  }

  @override
  bool shouldReclip(_RevealClipper oldClipper) =>
      reveal != oldClipper.reveal || origin != oldClipper.origin;
}

class _StoryBars extends StatelessWidget {
  const _StoryBars({required this.card, required this.progress});

  final int card;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final color = _isLight(card) ? _ink : Colors.white;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
        child: Column(
          children: [
            Row(
              children: [
                for (var i = 0; i < wrapCards; i++)
                  Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: i < card
                            ? 1
                            : i == card
                            ? progress.clamp(0.0, 1.0)
                            : 0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Text(
                    'YOUR 2026',
                    style: _type(
                      11,
                      color,
                      spacing: 2.2,
                      weight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'MOTION / 028',
                    style: _type(
                      11,
                      color.withValues(alpha: 0.6),
                      spacing: 2.2,
                      weight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rise extends StatelessWidget {
  const _Rise({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Curves.easeOutCubic.transform(progress);
    return ClipRect(
      child: FractionalTranslation(
        translation: Offset(0, 1.05 * (1 - p)),
        child: child,
      ),
    );
  }
}

class _Pop extends StatelessWidget {
  const _Pop({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Curves.easeOutBack.transform(progress);
    return Opacity(
      opacity: progress.clamp(0.0, 1.0),
      child: Transform.translate(offset: Offset(0, 24 * (1 - p)), child: child),
    );
  }
}

class _WrapCard extends StatelessWidget {
  const _WrapCard({super.key, required this.card, required this.local});

  final int card;
  final double local;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _backgrounds[card],
      child: switch (card) {
        0 => _IntroCard(local),
        1 => _MinutesCard(local),
        2 => _GenreCard(local),
        3 => _ArtistsCard(local),
        4 => _SongCard(local),
        _ => _SummaryCard(local),
      },
    );
  }
}

class _CardFrame extends StatelessWidget {
  const _CardFrame({required this.child, this.art});

  final Widget child;
  final CustomPainter? art;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (art != null) CustomPaint(painter: art),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(26, 74, 26, 36),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard(this.local);

  final double local;

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      art: _IntroArt(local),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          for (final (i, line) in ['Your', 'year in', 'sound.'].indexed)
            _Rise(
              progress: _seg(local, 0.35 + i * 0.14, 0.85 + i * 0.14),
              child: Text(
                line,
                style: _type(76, i == 2 ? _lime : Colors.white),
              ),
            ),
          const SizedBox(height: 18),
          _Rise(
            progress: _seg(local, 0.95, 1.4),
            child: Text(
              'Twelve months. One soundtrack.',
              style: _type(
                17,
                Colors.white70,
                weight: FontWeight.w600,
                spacing: 0,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MinutesCard extends StatelessWidget {
  const _MinutesCard(this.local);

  final double local;

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      art: _WaveArt(local, _ink),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 60),
          _Rise(
            progress: _seg(local, 0.25, 0.7),
            child: Text('You listened for', style: _type(30, _ink)),
          ),
          const SizedBox(height: 14),
          FittedBox(
            child: Text(
              wrapGrouped(wrapMinutesAt(local)),
              key: const Key('wrap-minutes'),
              style: _type(
                110,
                _ink,
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
          _Rise(
            progress: _seg(local, 0.9, 1.3),
            child: Text('minutes.', style: _type(46, _ink)),
          ),
          const Spacer(),
          _Pop(
            progress: _seg(local, 1.55, 1.95),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _ink,
                borderRadius: BorderRadius.circular(40),
              ),
              child: Text(
                "That's 33 days of nonstop sound.",
                style: _type(15, _lime, weight: FontWeight.w700, spacing: 0),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _GenreCard extends StatelessWidget {
  const _GenreCard(this.local);

  final double local;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF1A0712);
    return _CardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          _Rise(
            progress: _seg(local, 0.2, 0.6),
            child: Text('Your top genre', style: _type(30, ink)),
          ),
          const SizedBox(height: 30),
          for (final (i, genre) in wrapGenres.indexed) ...[
            LayoutBuilder(
              builder: (context, box) {
                final grow = Curves.easeOutCubic.transform(
                  _seg(local, 0.4 + i * 0.09, 1.25 + i * 0.09),
                );
                return Row(
                  children: [
                    Container(
                      width: (box.maxWidth - 8) * genre.$2 * grow,
                      height: 38,
                      decoration: BoxDecoration(
                        color: i == 0 ? ink : ink.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: const EdgeInsets.only(left: 12),
                      alignment: Alignment.centerLeft,
                      child: Opacity(
                        opacity: _seg(local, 0.8 + i * 0.09, 1.0 + i * 0.09),
                        child: Text(
                          genre.$1,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          softWrap: false,
                          style: _type(
                            15,
                            i == 0 ? _pink : ink,
                            weight: FontWeight.w800,
                            spacing: 0,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 10),
          ],
          const Spacer(),
          _Rise(
            progress: _seg(local, 1.4, 1.85),
            child: Text('Bedroom\nPop.', style: _type(76, ink)),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

class _ArtistsCard extends StatelessWidget {
  const _ArtistsCard(this.local);

  final double local;

  static const _avatars = [_amber, _pink, _lime, _coral, _cream];

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      art: _DotsArt(local),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          _Rise(
            progress: _seg(local, 0.2, 0.6),
            child: Text('Your top\nartists', style: _type(54, _amber)),
          ),
          const SizedBox(height: 34),
          for (final (i, name) in wrapArtists.indexed)
            Builder(
              builder: (context) {
                final p = Curves.easeOutCubic.transform(
                  _seg(local, 0.45 + i * 0.12, 0.95 + i * 0.12),
                );
                final size = i == 0 ? 76.0 : 54.0;
                return Opacity(
                  opacity: p,
                  child: Transform.translate(
                    offset: Offset(220 * (1 - p), 0),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 22),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 30,
                            child: Text(
                              '${i + 1}',
                              style: _type(22, Colors.white54),
                            ),
                          ),
                          Container(
                            width: size,
                            height: size,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _avatars[i],
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              name[0],
                              style: _type(size * 0.45, _teal),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Flexible(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _type(
                                i == 0 ? 34 : 27,
                                i == 0 ? _amber : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _SongCard extends StatelessWidget {
  const _SongCard(this.local);

  final double local;

  @override
  Widget build(BuildContext context) {
    final enter = Curves.easeOutBack.transform(_seg(local, 0.25, 0.95));
    final slide = Curves.easeOutCubic.transform(_seg(local, 0.8, 1.4));
    return _CardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _Rise(
            progress: _seg(local, 0.15, 0.55),
            child: Text(
              'Your top song',
              style: _type(22, Colors.white60, weight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 26),
          SizedBox(
            height: 250,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 20 + 110 * slide,
                  top: 5,
                  child: Transform.rotate(
                    angle: local * 2.6,
                    child: const CustomPaint(
                      size: Size(240, 240),
                      painter: _VinylArt(),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, 40 * (1 - enter)),
                  child: Transform.rotate(
                    angle: -0.14 * (1 - enter),
                    child: Transform.scale(
                      scale: 0.6 + 0.4 * enter,
                      alignment: Alignment.bottomLeft,
                      child: Opacity(
                        opacity: _seg(local, 0.25, 0.45),
                        child: const CustomPaint(
                          size: Size(250, 250),
                          painter: _AlbumArt(),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 34),
          _Rise(
            progress: _seg(local, 0.7, 1.15),
            child: Text(wrapSongs.first, style: _type(48, Colors.white)),
          ),
          const SizedBox(height: 8),
          _Rise(
            progress: _seg(local, 0.85, 1.3),
            child: Text(
              wrapArtists.first,
              style: _type(22, _coral, weight: FontWeight.w800),
            ),
          ),
          const Spacer(),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${wrapPlaysAt(local)}',
                  style: _type(64, Colors.white).copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                TextSpan(
                  text: '  plays',
                  style: _type(22, Colors.white54, weight: FontWeight.w800),
                ),
              ],
            ),
            key: const Key('wrap-plays'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(this.local);

  final double local;

  double _at(int i) => _seg(local, 0.3 + i * 0.1, 0.75 + i * 0.1);

  @override
  Widget build(BuildContext context) {
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: _type(12, _ink.withValues(alpha: 0.55), spacing: 1.6),
      ),
    );

    Widget ranked(List<String> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, item) in items.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Text(
              '${i + 1}  $item',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _type(
                17,
                _ink,
                weight: i == 0 ? FontWeight.w900 : FontWeight.w600,
                spacing: -0.2,
                height: 1.2,
              ),
            ),
          ),
      ],
    );

    return _CardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          _Pop(
            progress: _at(0),
            child: Row(
              children: [
                const CustomPaint(size: Size(170, 170), painter: _AlbumArt()),
                const SizedBox(width: 18),
                Expanded(
                  child: Text('My 2026\nin sound', style: _type(36, _ink)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 44),
          _Pop(
            progress: _at(1),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [label('Top artists'), ranked(wrapArtists)],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [label('Top songs'), ranked(wrapSongs)],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 44),
          _Pop(
            progress: _at(2),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label('Minutes'),
                      Text(wrapGrouped(wrapMinutes), style: _type(40, _ink)),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label('Top genre'),
                      Text('Bedroom\nPop', style: _type(32, _ink)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          _Pop(
            progress: _at(3),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: _ink,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Text(
                    '@aftaab.dev',
                    style: _type(
                      17,
                      _cream,
                      weight: FontWeight.w800,
                      spacing: 0,
                    ),
                  ),
                  const Spacer(),
                  Text('SHARE', style: _type(12, _lime, spacing: 2)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class _IntroArt extends CustomPainter {
  const _IntroArt(this.local);

  final double local;

  @override
  void paint(Canvas canvas, Size size) {
    final grow = Curves.easeOutBack.transform(_seg(local, 0.0, 0.7));
    final sun = Offset(size.width * 0.7, size.height * 0.3);
    final radius = 128 * grow;
    if (radius > 0) {
      canvas.save();
      canvas.clipPath(
        Path()..addOval(Rect.fromCircle(center: sun, radius: radius)),
      );
      canvas.drawCircle(sun, radius, Paint()..color = _lime);
      canvas.translate(sun.dx, sun.dy);
      canvas.rotate(-0.5 + local * 0.35);
      final stripe = Paint()..color = _violet;
      for (var i = -6; i <= 6; i++) {
        canvas.drawRect(Rect.fromLTWH(-200, i * 26.0, 400, 9), stripe);
      }
      canvas.restore();
    }

    final pill = Curves.easeOutCubic.transform(_seg(local, 0.15, 0.85));
    canvas.save();
    canvas.translate(
      -260 + (size.width * 0.18 + 260) * pill,
      size.height * 0.47,
    );
    canvas.rotate(-0.42);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-130, -38, 260, 76),
        const Radius.circular(38),
      ),
      Paint()..color = _pink,
    );
    canvas.restore();

    final spark = Curves.easeOutBack.transform(_seg(local, 0.3, 0.8));
    if (spark > 0) {
      canvas.save();
      canvas.translate(size.width * 0.2, size.height * 0.2);
      canvas.rotate(local * 1.6);
      canvas.scale(spark);
      final star = Path();
      for (var i = 0; i < 8; i++) {
        final r = i.isEven ? 36.0 : 9.0;
        final a = i * math.pi / 4;
        final p = Offset.fromDirection(a, r);
        i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(star..close(), Paint()..color = Colors.white);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_IntroArt oldDelegate) => local != oldDelegate.local;
}

class _WaveArt extends CustomPainter {
  const _WaveArt(this.local, this.color);

  final double local;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width + 30, size.height + 30);
    for (var k = 0; k < 7; k++) {
      final r = (k * 90 + local * 70) % 630;
      final fade = 1 - r / 630;
      canvas.drawCircle(
        origin,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22
          ..color = color.withValues(alpha: 0.09 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(_WaveArt oldDelegate) => local != oldDelegate.local;
}

class _DotsArt extends CustomPainter {
  const _DotsArt(this.local);

  final double local;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.06);
    for (var row = 0; row < 26; row++) {
      for (var col = 0; col < 12; col++) {
        final wave = math.sin(col * 0.6 + row * 0.35 - local * 3);
        canvas.drawCircle(
          Offset(18 + col * 34.0, 18 + row * 34.0),
          3 + 2.5 * wave,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DotsArt oldDelegate) => local != oldDelegate.local;
}

class _AlbumArt extends CustomPainter {
  const _AlbumArt();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final art = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(s * 0.03),
    );
    canvas.save();
    canvas.clipRRect(art);
    canvas.drawRect(Offset.zero & size, Paint()..color = _coral);
    canvas.drawCircle(Offset(0, s), s * 0.78, Paint()..color = _cream);
    canvas.drawCircle(Offset(0, s), s * 0.52, Paint()..color = _violet);
    canvas.drawCircle(Offset(0, s), s * 0.26, Paint()..color = _lime);
    canvas.drawCircle(
      Offset(s * 0.74, s * 0.28),
      s * 0.16,
      Paint()..color = _night,
    );
    final bar = Paint()..color = _night;
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(s * 0.62, s * (0.62 + i * 0.1), s * 0.3, s * 0.045),
        bar,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AlbumArt oldDelegate) => false;
}

class _VinylArt extends CustomPainter {
  const _VinylArt();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF050407));
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.07);
    for (var g = r * 0.42; g < r * 0.96; g += 6) {
      canvas.drawCircle(c, g, groove);
    }
    canvas.drawCircle(c, r * 0.34, Paint()..color = _coral);
    canvas.drawRect(
      Rect.fromCenter(
        center: c.translate(0, -r * 0.17),
        width: r * 0.3,
        height: r * 0.06,
      ),
      Paint()..color = _night,
    );
    canvas.drawCircle(c, r * 0.04, Paint()..color = _night);
  }

  @override
  bool shouldRepaint(_VinylArt oldDelegate) => false;
}
