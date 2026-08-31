import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const FloatingBubbleNavigationApp());

class FloatingBubbleNavigationApp extends StatelessWidget {
  const FloatingBubbleNavigationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF080A10),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: '.AppleSystemUIFont',
        ),
      ),
      home: const FloatingBubbleNavigationDemo(),
    );
  }
}

class FloatingBubbleNavigationDemo extends StatefulWidget {
  const FloatingBubbleNavigationDemo({super.key, this.autoPlay = true});

  final bool autoPlay;

  @override
  State<FloatingBubbleNavigationDemo> createState() =>
      _FloatingBubbleNavigationDemoState();
}

class _FloatingBubbleNavigationDemoState
    extends State<FloatingBubbleNavigationDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _travel;
  Timer? _loopTimer;
  Timer? _resumeTimer;
  int _selectedIndex = 0;
  int _contentFromIndex = 0;
  double _fromPosition = 0;

  static const _destinations = <_BubbleDestination>[
    _BubbleDestination(
      label: 'Home',
      title: 'Your\ncreative pulse.',
      kicker: 'TODAY / 08:42',
      icon: Icons.home_rounded,
      color: Color(0xFF7C6CFF),
      cards: ['Motion systems', 'Saved references', 'Weekly rhythm'],
    ),
    _BubbleDestination(
      label: 'Explore',
      title: 'Find your\nnext signal.',
      kicker: 'CURATED / 24',
      icon: Icons.explore_rounded,
      color: Color(0xFFFF6E61),
      cards: ['Editorial UI', 'Kinetic type', 'Spatial motion'],
    ),
    _BubbleDestination(
      label: 'Saved',
      title: 'Ideas worth\nkeeping.',
      kicker: 'COLLECTION / 12',
      icon: Icons.bookmark_rounded,
      color: Color(0xFF55D7B5),
      cards: ['Spring studies', 'Glass surfaces', 'Micro moments'],
    ),
    _BubbleDestination(
      label: 'Profile',
      title: 'Make motion\nyour signature.',
      kicker: 'STUDIO / ACTIVE',
      icon: Icons.person_rounded,
      color: Color(0xFFFFC64C),
      cards: ['12 published', '38 drafts', '4 collections'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _travel =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 760),
          )
          ..value = 1
          ..addListener(() => setState(() {}));
    if (widget.autoPlay) _scheduleLoop(const Duration(milliseconds: 1600));
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    _resumeTimer?.cancel();
    _travel.dispose();
    super.dispose();
  }

  double get _position {
    final eased = Curves.easeInOutCubic.transform(_travel.value);
    return _fromPosition + (_selectedIndex - _fromPosition) * eased;
  }

  void _scheduleLoop(Duration delay) {
    _loopTimer?.cancel();
    _loopTimer = Timer(delay, () {
      if (!mounted || !widget.autoPlay) return;
      _select((_selectedIndex + 1) % _destinations.length, manual: false);
      _scheduleLoop(const Duration(milliseconds: 2400));
    });
  }

  void _select(int index, {bool manual = true}) {
    if (index == _selectedIndex && _travel.isCompleted) return;
    if (manual) {
      _loopTimer?.cancel();
      _resumeTimer?.cancel();
    }
    final currentPosition = _position;
    final visibleIndex = _travel.value < 0.56
        ? _contentFromIndex
        : _selectedIndex;
    setState(() {
      _fromPosition = currentPosition;
      _contentFromIndex = visibleIndex;
      _selectedIndex = index;
    });
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _travel.value = 1;
    } else {
      _travel.forward(from: 0);
    }
    if (manual && widget.autoPlay) {
      _resumeTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) _scheduleLoop(Duration.zero);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final destination = _destinations[_selectedIndex];
    final oldDestination = _destinations[_contentFromIndex];
    final contentT = Curves.easeOutCubic.transform(
      ((_travel.value - 0.42) / 0.58).clamp(0, 1),
    );

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xFF080A10)),
          _BubbleBackdrop(color: destination.color, progress: contentT),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 46, 24, 128),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(
                    opacity: 1 - contentT,
                    child: _DestinationContent(destination: oldDestination),
                  ),
                  Opacity(
                    opacity: contentT,
                    child: Transform.translate(
                      offset: Offset(0, reduceMotion ? 0 : 22 * (1 - contentT)),
                      child: _DestinationContent(destination: destination),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                child: _BubbleRail(
                  destinations: _destinations,
                  selectedIndex: _selectedIndex,
                  position: _position,
                  travelProgress: _travel.value,
                  reduceMotion: reduceMotion,
                  onSelected: _select,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleRail extends StatelessWidget {
  const _BubbleRail({
    required this.destinations,
    required this.selectedIndex,
    required this.position,
    required this.travelProgress,
    required this.reduceMotion,
    required this.onSelected,
  });

  final List<_BubbleDestination> destinations;
  final int selectedIndex;
  final double position;
  final double travelProgress;
  final bool reduceMotion;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final railWidth = constraints.maxWidth;
          final step = railWidth / destinations.length;
          final x = step * (position + 0.5);
          final jump = reduceMotion
              ? 0.0
              : math.sin(travelProgress * math.pi) * 34;
          final squash = reduceMotion
              ? 1.0
              : 1 - math.sin(travelProgress * math.pi) * 0.14;
          final destination = destinations[selectedIndex];

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 72,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xEC171922),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white12),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x66000000),
                        blurRadius: 30,
                        offset: Offset(0, 18),
                      ),
                    ],
                  ),
                  child: Row(
                    children: List.generate(destinations.length, (index) {
                      final item = destinations[index];
                      final selected = index == selectedIndex;
                      return Expanded(
                        child: Semantics(
                          button: true,
                          selected: selected,
                          label: item.label,
                          child: InkResponse(
                            key: ValueKey('bubble-tab-$index'),
                            onTap: () => onSelected(index),
                            radius: 34,
                            child: SizedBox.expand(
                              child: Icon(
                                item.icon,
                                color: selected
                                    ? Colors.transparent
                                    : Colors.white38,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              Positioned(
                left: x - 28,
                bottom: 22 + jump,
                child: Transform.scale(
                  scaleX: 1 / squash,
                  scaleY: squash,
                  child: Container(
                    key: const Key('floating-carrier-orb'),
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: destination.color,
                      border: Border.all(color: Colors.white54),
                      boxShadow: [
                        BoxShadow(
                          color: destination.color.withValues(alpha: 0.48),
                          blurRadius: 24,
                        ),
                      ],
                    ),
                    child: Icon(
                      destination.icon,
                      color: const Color(0xFF0A0B10),
                      size: 25,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DestinationContent extends StatelessWidget {
  const _DestinationContent({required this.destination});
  final _BubbleDestination destination;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'ORBIT / MOBILE',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.2,
              ),
            ),
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: destination.color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 72),
        Text(
          destination.kicker,
          style: TextStyle(
            color: destination.color,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.4,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          destination.title,
          key: ValueKey('bubble-page-${destination.label.toLowerCase()}'),
          style: const TextStyle(
            height: 0.92,
            fontSize: 45,
            fontWeight: FontWeight.w900,
            letterSpacing: -2.1,
          ),
        ),
        const Spacer(),
        ...destination.cards.asMap().entries.map(
          (entry) => Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.065),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(
              children: [
                Text(
                  '0${entry.key + 1}',
                  style: TextStyle(
                    color: destination.color,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  entry.value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_outward_rounded,
                  size: 17,
                  color: Colors.white38,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BubbleBackdrop extends StatelessWidget {
  const _BubbleBackdrop({required this.color, required this.progress});
  final Color color;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          right: -180,
          bottom: -120,
          child: Container(
            width: 520,
            height: 520,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [color.withValues(alpha: 0.2), Colors.transparent],
              ),
            ),
          ),
        ),
        Positioned(
          left: -210,
          top: -150,
          child: Transform.scale(
            scale: 0.55 + progress * 0.45,
            child: Container(
              width: 440,
              height: 440,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [color.withValues(alpha: 0.13), Colors.transparent],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BubbleDestination {
  const _BubbleDestination({
    required this.label,
    required this.title,
    required this.kicker,
    required this.icon,
    required this.color,
    required this.cards,
  });

  final String label;
  final String title;
  final String kicker;
  final IconData icon;
  final Color color;
  final List<String> cards;
}
