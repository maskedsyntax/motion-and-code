import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'demo_catalog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MotionAndCodeFlutterApp());
}

class MotionAndCodeFlutterApp extends StatelessWidget {
  const MotionAndCodeFlutterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Motion & Code — Flutter',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF070708),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFF3F0EC),
          surface: Color(0xFF111113),
        ),
        fontFamily: '.AppleSystemUIFont',
      ),
      home: const DemoGalleryPage(),
    );
  }
}

class DemoGalleryPage extends StatelessWidget {
  const DemoGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        key: const Key('demo-gallery'),
        physics: const BouncingScrollPhysics(),
        slivers: [
          const SliverToBoxAdapter(child: _GalleryHeader()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 40),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) => DemoCard(demo: demoCatalog[index]),
                childCount: demoCatalog.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 12,
                childAspectRatio: 0.56,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GalleryHeader extends StatelessWidget {
  const _GalleryHeader();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'MOTION / CODE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.8,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF3A393D)),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${demoCatalog.length} STUDIES',
                    style: const TextStyle(
                      color: Color(0xFFA7A3AA),
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
              'FLUTTER\nANIMATIONS',
              key: Key('gallery-title'),
              style: TextStyle(
                height: 0.88,
                fontSize: 43,
                fontWeight: FontWeight.w900,
                letterSpacing: -2.1,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'SELECT A STUDY TO PLAY',
              style: TextStyle(
                color: Color(0xFF77747C),
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DemoCard extends StatelessWidget {
  const DemoCard({super.key, required this.demo});

  final DemoDefinition demo;

  void _open(BuildContext context) {
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        settings: RouteSettings(name: demo.routeName),
        builder: (_) => DemoPlayerPage(demo: demo),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Play ${demo.title}',
      child: GestureDetector(
        key: ValueKey('demo-card-${demo.id.name}'),
        onTap: () => _open(context),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: demo.accent.withValues(alpha: 0.15)),
              Image.asset(
                demo.previewAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _PreviewFallback(demo: demo),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0x22000000),
                      Color(0xF2000000),
                    ],
                    stops: [0.28, 0.56, 1],
                  ),
                ),
              ),
              Positioned(
                left: 11,
                top: 11,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xC80A0A0B),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    demo.number.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 13,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      demo.category,
                      style: TextStyle(
                        color: demo.accent,
                        fontSize: 7,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      demo.title,
                      maxLines: 2,
                      style: const TextStyle(
                        height: 1.02,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      demo.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        height: 1.25,
                        color: Color(0xFFAAA6AE),
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewFallback extends StatelessWidget {
  const _PreviewFallback({required this.demo});
  final DemoDefinition demo;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.5),
          radius: 1.15,
          colors: [demo.accent.withValues(alpha: 0.5), const Color(0xFF09090B)],
        ),
      ),
      child: Center(
        child: Text(
          demo.number.toString().padLeft(2, '0'),
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.13),
            fontSize: 72,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class DemoPlayerPage extends StatelessWidget {
  const DemoPlayerPage({super.key, required this.demo});

  final DemoDefinition demo;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      child: Stack(
        fit: StackFit.expand,
        children: [
          KeyedSubtree(
            key: ValueKey('demo-player-${demo.id.name}'),
            child: demo.builder(),
          ),
          Positioned(
            left: 12,
            top: 0,
            child: SafeArea(
              child: Material(
                color: const Color(0xB809090A),
                shape: const CircleBorder(),
                child: IconButton(
                  key: const Key('gallery-back-button'),
                  tooltip: 'Back to gallery',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(CupertinoIcons.chevron_back, size: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
