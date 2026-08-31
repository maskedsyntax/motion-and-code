import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator AI+',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0C10),
        fontFamily: '.AppleSystemUIFont',
        splashFactory: NoSplash.splashFactory,
      ),
      home: const CalculatorScreen(),
    );
  }
}

enum _Op { add, sub, mul, div }

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen>
    with TickerProviderStateMixin {
  String _display = '0';
  String _expression = '';
  double? _lhs;
  _Op? _op;
  bool _fresh = true; // next digit replaces display
  bool _unlocked = false;
  bool _showingWrong = false;

  // Confetti after fake payment
  final List<_Particle> _particles = [];
  Ticker? _ticker;
  Duration _lastTick = Duration.zero;

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    if (_particles.isEmpty) {
      _ticker?.stop();
      _lastTick = Duration.zero;
      return;
    }
    final dt = _lastTick == Duration.zero
        ? 1 / 60
        : (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    setState(() {
      for (final p in _particles) {
        p.update(dt);
      }
      _particles.removeWhere((p) => p.dead);
      if (_particles.isEmpty) {
        _ticker?.stop();
        _lastTick = Duration.zero;
      }
    });
  }

  void _burstConfetti(Offset origin) {
    final rand = math.Random();
    const colors = [
      Color(0xFFF5C445),
      Color(0xFF34D399),
      Color(0xFF8B6CF0),
      Color(0xFFFB7185),
      Color(0xFF60A5FA),
    ];
    for (var i = 0; i < 80; i++) {
      final a = rand.nextDouble() * math.pi * 2;
      final sp = 140 + rand.nextDouble() * 320;
      _particles.add(
        _Particle(
          pos: origin,
          vel: Offset(math.cos(a) * sp, math.sin(a) * sp - 100),
          rot: rand.nextDouble() * 6,
          rotVel: (rand.nextDouble() - 0.5) * 12,
          size: 5 + rand.nextDouble() * 5,
          life: 1.4 + rand.nextDouble(),
          color: colors[rand.nextInt(colors.length)],
        ),
      );
    }
    _ticker ??= createTicker(_onTick);
    _lastTick = Duration.zero;
    if (!(_ticker?.isActive ?? false)) _ticker!.start();
  }

  void _tapDigit(String d) {
    HapticFeedback.selectionClick();
    setState(() {
      _showingWrong = false;
      if (_fresh || _display == '0') {
        _display = d;
        _fresh = false;
      } else if (_display.length < 12) {
        _display += d;
      }
    });
  }

  void _tapDot() {
    HapticFeedback.selectionClick();
    setState(() {
      _showingWrong = false;
      if (_fresh) {
        _display = '0.';
        _fresh = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _tapOp(_Op op, String symbol) {
    HapticFeedback.selectionClick();
    setState(() {
      _showingWrong = false;
      final n = double.tryParse(_display) ?? 0;
      if (_lhs != null && _op != null && !_fresh) {
        // chain: compute previous first (correct math for chaining)
        _lhs = _computeCorrect(_lhs!, _op!, n);
        _display = _fmt(_lhs!);
      } else {
        _lhs = n;
      }
      _op = op;
      _expression = '${_fmt(_lhs!)} $symbol';
      _fresh = true;
    });
  }

  void _tapClear() {
    HapticFeedback.mediumImpact();
    setState(() {
      _display = '0';
      _expression = '';
      _lhs = null;
      _op = null;
      _fresh = true;
      _showingWrong = false;
    });
  }

  void _tapBackspace() {
    HapticFeedback.selectionClick();
    setState(() {
      _showingWrong = false;
      if (_fresh || _display.length <= 1) {
        _display = '0';
        _fresh = true;
      } else {
        _display = _display.substring(0, _display.length - 1);
      }
    });
  }

  void _tapEquals() {
    HapticFeedback.mediumImpact();
    if (_lhs == null || _op == null) return;
    final rhs = double.tryParse(_display) ?? 0;

    if (!_unlocked) {
      // Remember pending calc, show paywall
      _showPaywall(rhs);
      return;
    }

    _revealWrongAnswer(rhs);
  }

  void _showPaywall(double rhs) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _PaywallSheet(
        onUpgrade: () {
          Navigator.of(ctx).pop();
          _runFakePayment(rhs);
        },
      ),
    );
  }

  Future<void> _runFakePayment(double rhs) async {
    final paid = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder: (ctx) =>
          _PaymentSheet(onDone: () => Navigator.of(ctx).pop(true)),
    );

    if (paid == true && mounted) {
      setState(() => _unlocked = true);
      final size = MediaQuery.sizeOf(context);
      _burstConfetti(Offset(size.width / 2, size.height * 0.45));
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (mounted) _revealWrongAnswer(rhs);
    }
  }

  void _revealWrongAnswer(double rhs) {
    if (_lhs == null || _op == null) return;
    final left = _lhs!;
    final op = _op!;
    // Always wrong: correct result + 1 (or 5 for the classic 2+2 gag)
    final correct = _computeCorrect(left, op, rhs);
    double wrong;
    if (left == 2 && rhs == 2 && op == _Op.add) {
      wrong = 5; // the classic
    } else {
      wrong = correct + 1;
      if (wrong == correct) wrong = correct + 2;
    }

    setState(() {
      _expression = '${_fmt(left)} ${_sym(op)} ${_fmt(rhs)} =';
      _display = _fmt(wrong);
      _lhs = null;
      _op = null;
      _fresh = true;
      _showingWrong = true;
    });
  }

  double _computeCorrect(double a, _Op op, double b) {
    switch (op) {
      case _Op.add:
        return a + b;
      case _Op.sub:
        return a - b;
      case _Op.mul:
        return a * b;
      case _Op.div:
        return b == 0 ? double.nan : a / b;
    }
  }

  String _sym(_Op op) {
    switch (op) {
      case _Op.add:
        return '+';
      case _Op.sub:
        return '−';
      case _Op.mul:
        return '×';
      case _Op.div:
        return '÷';
    }
  }

  String _fmt(double n) {
    if (n.isNaN) return 'Error';
    if (n.isInfinite) return '∞';
    if (n == n.roundToDouble()) return n.toInt().toString();
    var s = n.toStringAsFixed(8);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    s = s.replaceFirst(RegExp(r'\.$'), '');
    return s;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: _Bg()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                children: [
                  _Header(unlocked: _unlocked),
                  const SizedBox(height: 16),
                  _Display(
                    expression: _expression,
                    value: _display,
                    wrong: _showingWrong,
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _Keypad(
                      onDigit: _tapDigit,
                      onDot: _tapDot,
                      onClear: _tapClear,
                      onBackspace: _tapBackspace,
                      onAdd: () => _tapOp(_Op.add, '+'),
                      onSub: () => _tapOp(_Op.sub, '−'),
                      onMul: () => _tapOp(_Op.mul, '×'),
                      onDiv: () => _tapOp(_Op.div, '÷'),
                      onEquals: _tapEquals,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _ParticlePainter(_particles)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── UI pieces ───────────────────────────────────────────────────────────────

class _Bg extends StatelessWidget {
  const _Bg();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.3),
          radius: 1.2,
          colors: [Color(0xFF161A24), Color(0xFF07080C)],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool unlocked;
  const _Header({required this.unlocked});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8B6CF0), Color(0xFF5B21B6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.calculate_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Calculator AI+',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'AI-powered math',
                style: TextStyle(color: Color(0x66FFFFFF), fontSize: 11),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: unlocked
                ? const Color(0xFF34D399).withValues(alpha: 0.15)
                : const Color(0xFF8B6CF0).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: unlocked
                  ? const Color(0xFF34D399).withValues(alpha: 0.4)
                  : const Color(0xFF8B6CF0).withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            unlocked ? 'PRO' : 'FREE',
            style: TextStyle(
              color: unlocked
                  ? const Color(0xFF34D399)
                  : const Color(0xFF8B6CF0),
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    );
  }
}

class _Display extends StatelessWidget {
  final String expression;
  final String value;
  final bool wrong;

  const _Display({
    required this.expression,
    required this.value,
    required this.wrong,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0B10),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: wrong
              ? const Color(0xFFFB7185).withValues(alpha: 0.45)
              : const Color(0x14FFFFFF),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            height: 22,
            child: Text(
              expression,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: wrong ? const Color(0xFFFB7185) : Colors.white,
                fontSize: 52,
                fontWeight: FontWeight.w800,
                height: 1.05,
                letterSpacing: -1,
              ),
            ),
          ),
          if (wrong) ...[
            const SizedBox(height: 8),
            Text(
              'Result may vary  ·  AI-powered',
              style: TextStyle(
                color: const Color(0xFFFB7185).withValues(alpha: 0.75),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onDot;
  final VoidCallback onClear;
  final VoidCallback onBackspace;
  final VoidCallback onAdd;
  final VoidCallback onSub;
  final VoidCallback onMul;
  final VoidCallback onDiv;
  final VoidCallback onEquals;

  const _Keypad({
    required this.onDigit,
    required this.onDot,
    required this.onClear,
    required this.onBackspace,
    required this.onAdd,
    required this.onSub,
    required this.onMul,
    required this.onDiv,
    required this.onEquals,
  });

  @override
  Widget build(BuildContext context) {
    Widget row(List<Widget> kids) => Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            for (var i = 0; i < kids.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: kids[i]),
            ],
          ],
        ),
      ),
    );

    return Column(
      children: [
        row([
          _Key(label: 'AC', tone: _KeyTone.func, onTap: onClear),
          _Key(label: '⌫', tone: _KeyTone.func, onTap: onBackspace),
          _Key(label: '÷', tone: _KeyTone.op, onTap: onDiv),
          _Key(label: '×', tone: _KeyTone.op, onTap: onMul),
        ]),
        row([
          _Key(
            key: const ValueKey('k7'),
            label: '7',
            onTap: () => onDigit('7'),
          ),
          _Key(
            key: const ValueKey('k8'),
            label: '8',
            onTap: () => onDigit('8'),
          ),
          _Key(
            key: const ValueKey('k9'),
            label: '9',
            onTap: () => onDigit('9'),
          ),
          _Key(label: '−', tone: _KeyTone.op, onTap: onSub),
        ]),
        row([
          _Key(
            key: const ValueKey('k4'),
            label: '4',
            onTap: () => onDigit('4'),
          ),
          _Key(
            key: const ValueKey('k5'),
            label: '5',
            onTap: () => onDigit('5'),
          ),
          _Key(
            key: const ValueKey('k6'),
            label: '6',
            onTap: () => onDigit('6'),
          ),
          _Key(
            key: const ValueKey('k+'),
            label: '+',
            tone: _KeyTone.op,
            onTap: onAdd,
          ),
        ]),
        row([
          _Key(
            key: const ValueKey('k1'),
            label: '1',
            onTap: () => onDigit('1'),
          ),
          _Key(
            key: const ValueKey('k2'),
            label: '2',
            onTap: () => onDigit('2'),
          ),
          _Key(
            key: const ValueKey('k3'),
            label: '3',
            onTap: () => onDigit('3'),
          ),
          _Key(label: '.', onTap: onDot),
        ]),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 0),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _Key(
                    key: const ValueKey('k0'),
                    label: '0',
                    onTap: () => onDigit('0'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Key(
                    key: const ValueKey('k='),
                    label: '=',
                    tone: _KeyTone.equals,
                    onTap: onEquals,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

enum _KeyTone { num, op, func, equals }

class _Key extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final _KeyTone tone;

  const _Key({
    super.key,
    required this.label,
    required this.onTap,
    this.tone = _KeyTone.num,
  });

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> {
  bool _down = false;

  Color get _bg {
    switch (widget.tone) {
      case _KeyTone.num:
        return const Color(0xFF1A1D28);
      case _KeyTone.op:
        return const Color(0xFF2A2D3A);
      case _KeyTone.func:
        return const Color(0xFF252836);
      case _KeyTone.equals:
        return const Color(0xFFFFB020);
    }
  }

  Color get _fg {
    switch (widget.tone) {
      case _KeyTone.equals:
        return Colors.black;
      case _KeyTone.op:
        return const Color(0xFFFFB020);
      case _KeyTone.func:
        return const Color(0xFF8B6CF0);
      case _KeyTone.num:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) {
        setState(() => _down = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? 0.94 : 1,
        duration: const Duration(milliseconds: 80),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0x0DFFFFFF)),
            boxShadow: widget.tone == _KeyTone.equals
                ? [
                    BoxShadow(
                      color: const Color(0xFFFFB020).withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: _fg,
              fontSize: widget.tone == _KeyTone.equals ? 28 : 24,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Paywall ─────────────────────────────────────────────────────────────────

class _PaywallSheet extends StatelessWidget {
  final VoidCallback onUpgrade;
  const _PaywallSheet({required this.onUpgrade});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
      decoration: BoxDecoration(
        color: const Color(0xFF15161D),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: const Color(0xFFF5C445).withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 18),
          const FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_rounded, color: Color(0xFFF5C445), size: 18),
                SizedBox(width: 8),
                Text(
                  'UNLOCK RESULT',
                  style: TextStyle(
                    color: Color(0xFFF5C445),
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Your answer is ready.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PREMIUM',
                        style: TextStyle(
                          color: Color(0x66FFFFFF),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '\$4.99',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 10, left: 6),
                              child: Text(
                                '/mo',
                                style: TextStyle(
                                  color: Color(0x66FFFFFF),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '\$9.99',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.35),
                    fontSize: 12,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: const Color(0xFFFB7185),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF34D399).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '50% OFF',
                    style: TextStyle(
                      color: Color(0xFF34D399),
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _Feature(text: 'Correct answers'),
          const _Feature(text: 'Dark mode (it was free)'),
          const _Feature(text: '5,000 free AI credits'),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              onPressed: onUpgrade,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF5C445),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'UPGRADE NOW',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Auto-renews. Refundable in spirit only.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.25),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  final String text;
  const _Feature({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF34D399),
            size: 16,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Fake payment ────────────────────────────────────────────────────────────

class _PaymentSheet extends StatefulWidget {
  final VoidCallback onDone;
  const _PaymentSheet({required this.onDone});

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  int _phase = 0; // 0 confirm, 1 processing, 2 success

  Future<void> _pay() async {
    if (_phase != 0) return;
    HapticFeedback.mediumImpact();
    setState(() => _phase = 1);
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    setState(() => _phase = 2);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
      decoration: BoxDecoration(
        color: const Color(0xFF15161D),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0x14FFFFFF)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Confirm Payment',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Calculator AI+ Premium · \$4.99',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 22),
          GestureDetector(
            onTap: _phase == 0 ? _pay : null,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _phase == 0
                      ? const Color(0xFFF5C445).withValues(alpha: 0.35)
                      : const Color(0x14FFFFFF),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      '  Pay',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _phase == 0
                          ? 'Tap to pay · Face ID'
                          : _phase == 1
                          ? 'Contacting your bank…'
                          : 'Payment successful',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 64,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: _phase == 0
                  ? GestureDetector(
                      key: const ValueKey(0),
                      onTap: _pay,
                      child: const Icon(
                        Icons.face_rounded,
                        color: Color(0xFF8B6CF0),
                        size: 48,
                      ),
                    )
                  : _phase == 1
                  ? const SizedBox(
                      key: ValueKey(1),
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        color: Color(0xFFFFB020),
                        strokeWidth: 3,
                      ),
                    )
                  : Container(
                      key: const ValueKey(2),
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFF34D399),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF34D399,
                            ).withValues(alpha: 0.45),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
            ),
          ),
          if (_phase == 0) ...[
            const SizedBox(height: 8),
            Text(
              'Tap Pay or Face ID to continue',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.35),
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Confetti ────────────────────────────────────────────────────────────────

class _Particle {
  Offset pos;
  Offset vel;
  double rot;
  double rotVel;
  double size;
  double life;
  final Color color;
  bool dead = false;

  _Particle({
    required this.pos,
    required this.vel,
    required this.rot,
    required this.rotVel,
    required this.size,
    required this.life,
    required this.color,
  });

  void update(double dt) {
    pos += vel * dt;
    vel = Offset(vel.dx * 0.98, vel.dy * 0.98 + 380 * dt);
    rot += rotVel * dt;
    life -= dt;
    if (life <= 0) dead = true;
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  _ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final a = (p.life / 1.4).clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(p.pos.dx, p.pos.dy);
      canvas.rotate(p.rot);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: p.size,
          height: p.size * 0.55,
        ),
        paint..color = p.color.withValues(alpha: a),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
