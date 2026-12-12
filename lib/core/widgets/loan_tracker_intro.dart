// Private Offline Tracker: animated intro logo (concept G, interest coin).
// Pure Flutter, no extra packages.
//
// Timeline (1.8 s in total):
//   0.00–0.36 s  The coin with the % sign grows in and fades in.
//   0.18–0.90 s  The ring of 6 segments turns into place and appears faintly.
//   0.72–1.44 s  4 segments fill one after another, like monthly payments.
//   1.44–1.80 s  Short pause, then onFinished runs.
// If the user has turned on "Reduce Motion", the intro is skipped.

import 'package:flutter/material.dart';

/// Full-screen intro shown once per cold start, before the app's first screen.
/// The native iOS launch screen stays static (Apple requirement); its
/// background color matches this screen so the hand-off is seamless.
class IntroSplash extends StatelessWidget {
  const IntroSplash({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF0F172A) : null,
          gradient: dark
              ? null
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3B82F6), Color(0xFF6366F1)],
                ),
        ),
        child: LoanTrackerIntro(dark: dark, onFinished: onFinished),
      ),
    );
  }
}

class LoanTrackerIntro extends StatefulWidget {
  const LoanTrackerIntro({
    super.key,
    required this.onFinished,
    this.size = 160,
    this.dark = false,
  });

  final VoidCallback onFinished;
  final double size;
  final bool dark;

  @override
  State<LoanTrackerIntro> createState() => _LoanTrackerIntroState();
}

class _LoanTrackerIntroState extends State<LoanTrackerIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  bool _finished = false;

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    widget.onFinished();
  }

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _finish();
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ring = widget.dark ? const Color(0xFF60A5FA) : Colors.white;
    final track = widget.dark
        ? const Color(0xFF60A5FA).withValues(alpha: 0.24)
        : Colors.white.withValues(alpha: 0.28);
    return Semantics(
      label: 'Private Offline Tracker',
      image: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: _IntroPainter(
            animation: _controller,
            ring: ring,
            inner: Colors.white,
            track: track,
          ),
        ),
      ),
    );
  }
}

class _IntroPainter extends CustomPainter {
  _IntroPainter({
    required this.animation,
    required this.ring,
    required this.inner,
    required this.track,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Color ring;
  final Color inner;
  final Color track;

  static const double _deg = 3.141592653589793 / 180;

  // Progress of one stage, 0..1, between start and end of the whole timeline.
  double _stage(double start, double end, [Curve curve = Curves.easeOutCubic]) {
    final v = ((animation.value - start) / (end - start)).clamp(0.0, 1.0);
    return curve.transform(v);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // The design is drawn on a 100 x 100 grid, same as the SVG.
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    const center = Offset(50, 50);

    // 1. Ring of 6 segments: turns into place and fades in.
    final ringIn = _stage(0.10, 0.50);
    canvas.save();
    canvas.translate(50, 50);
    canvas.rotate(-120 * _deg * (1 - ringIn));
    canvas.translate(-50, -50);

    final rect = Rect.fromCircle(center: center, radius: 30);
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.butt
      ..color = track.withValues(alpha: track.a * ringIn);
    final fillPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.butt
      ..color = ring;

    for (var i = 0; i < 6; i++) {
      final start = (-90 + 6.68 + 60 * i) * _deg;
      const sweep = 46.6 * _deg;
      canvas.drawArc(rect, start, sweep, false, trackPaint);
      if (i < 4) {
        // Segments 1 to 4 fill one after another.
        final fill = _stage(0.40 + 0.10 * i, 0.50 + 0.10 * i);
        if (fill > 0) {
          canvas.drawArc(rect, start, sweep * fill, false, fillPaint);
        }
      }
    }
    canvas.restore();

    // 2. Coin with a % sign cut out: grows and fades in.
    final coinIn = _stage(0.0, 0.20, Curves.easeOutBack);
    final coinFade = _stage(0.0, 0.20);
    if (coinFade > 0) {
      final scale = 0.6 + 0.4 * coinIn;
      canvas.saveLayer(
        Rect.fromCircle(center: center, radius: 22),
        Paint()..color = Colors.black.withValues(alpha: coinFade),
      );
      canvas.translate(50, 50);
      canvas.scale(scale);
      canvas.translate(-50, -50);

      canvas.drawCircle(center, 16, Paint()..color = inner);

      final cut = Paint()..blendMode = BlendMode.clear;
      canvas.drawCircle(const Offset(44.6, 44.6), 3.4, cut);
      canvas.drawCircle(const Offset(55.4, 55.4), 3.4, cut);
      canvas.drawLine(
        const Offset(56.2, 43.8),
        const Offset(43.8, 56.2),
        Paint()
          ..blendMode = BlendMode.clear
          ..strokeWidth = 4.2
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IntroPainter old) =>
      old.ring != ring || old.inner != inner || old.track != track;
}
