import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker;

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';

/// Animated brand intro shown while the app starts (about 1.35 s).
///
/// The map pin draws itself and its arrow shoots out, the food cart rolls in
/// with speed lines and opens its awning, then the name rises into place.
class SplashScreen extends StatefulWidget {
  /// Plays the intro, then calls [onFinished].
  const SplashScreen({super.key, this.onFinished}) : waiting = false;

  /// The finished splash, held while a signed-in user's profile loads.
  /// A small spinner fades in at the bottom if that takes a while.
  const SplashScreen.waiting({super.key}) : waiting = true, onFinished = null;

  final bool waiting;

  /// Called once the intro has played to the end (straight away when
  /// animations are turned off).
  final VoidCallback? onFinished;

  /// Length of the intro when the phone keeps up. On slow frames it pauses
  /// rather than skipping, so it can take a little longer.
  static const introDuration = Duration(milliseconds: 1350);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static final double _introMs = SplashScreen.introDuration.inMilliseconds
      .toDouble();

  late final Ticker _ticker;
  final _ms = ValueNotifier<double>(0);
  Duration _lastTick = Duration.zero;
  bool _started = false;

  static const _wordmark = TextStyle(
    fontSize: 34,
    height: 1.1,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
  );

  Timer? _slowTimer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    if (widget.waiting) {
      _slowTimer = Timer(
        const Duration(milliseconds: 900),
        () => setState(() => _slow = true),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Waiting, or "Remove animations" is on in accessibility settings: show the end.
    if (widget.waiting || MediaQuery.disableAnimationsOf(context)) {
      _ms.value = _introMs;
      if (!widget.waiting) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => widget.onFinished?.call(),
        );
      }
    } else {
      _ticker.start();
    }
  }

  /// Moves the intro on by the time since the last frame, but by at most about
  /// two frames: when start-up work stalls the phone (debug builds do this a
  /// lot), the intro pauses there instead of jumping ahead unseen.
  void _tick(Duration elapsed) {
    final stepMs = (elapsed - _lastTick).inMicroseconds / 1000;
    _lastTick = elapsed;
    _ms.value = math.min(_ms.value + math.min(stepMs, 34), _introMs);
    if (_ms.value == _introMs) {
      _ticker.stop();
      widget.onFinished?.call();
    }
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _ticker.dispose();
    _ms.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VendrgoColors.splash,
      body: Stack(
        children: [
          Center(
            child: AnimatedBuilder(
              animation: _ms,
              builder: (context, _) => _frame(_ms.value),
            ),
          ),
          if (widget.waiting)
            Positioned(
              left: 0,
              right: 0,
              bottom: 48 + MediaQuery.paddingOf(context).bottom,
              child: AnimatedOpacity(
                opacity: _slow ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: const Center(
                  child: SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: _MarkPainter.orange,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// One frame of the intro, [ms] milliseconds in.
  Widget _frame(double ms) {
    final rise = _step(ms, 880, 1240, Curves.easeInOutCubic);

    return Transform.translate(
      // The pin starts in the middle of the screen, then rises to make room for the name.
      offset: Offset(0, (1 - rise) * 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: _MarkPainter.markSize,
            painter: _MarkPainter(
              ring: _step(ms, 0, 480, Curves.easeInOutCubic),
              arrowHead: _step(ms, 430, 640, Curves.easeOutBack),
              cart: _step(ms, 300, 820),
              speedLines: _step(ms, 420, 820, Curves.linear),
              awning: _step(ms, 720, 980, Curves.easeOutBack),
            ),
          ),
          const SizedBox(height: 18),
          Semantics(
            label: 'VendrGo',
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  _risingWord(
                    _step(ms, 920, 1220),
                    'Vendr',
                    _MarkPainter.green,
                  ),
                  _risingWord(
                    _step(ms, 990, 1290, Curves.easeOutBack),
                    'Go',
                    _MarkPainter.orange,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Opacity(
            opacity: _step(ms, 1080, 1350),
            child: const Text(
              'Find what’s open near you',
              style: VendrgoText.bodySecondary,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _risingWord(double t, String text, Color color) {
    return Opacity(
      opacity: t.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, (1 - t) * 16),
        child: Text(text, style: _wordmark.copyWith(color: color)),
      ),
    );
  }

  /// Progress of one part of the intro: 0 until [from] ms, 1 from [to] ms.
  static double _step(
    double ms,
    double from,
    double to, [
    Curve curve = Curves.easeOutCubic,
  ]) {
    return curve.transform(((ms - from) / (to - from)).clamp(0.0, 1.0));
  }
}

/// Switches screens the way the splash leaves: the old screen dissolves away
/// on top of the new one, which stays solid underneath so nothing flashes.
class SplashDissolve extends StatelessWidget {
  const SplashDissolve({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      layoutBuilder: (current, previous) =>
          Stack(alignment: Alignment.center, children: [?current, ...previous]),
      transitionBuilder: (child, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, child) => Opacity(
          opacity: animation.status == AnimationStatus.reverse
              ? animation.value
              : 1,
          child: child,
        ),
        child: child,
      ),
      child: child,
    );
  }
}

/// The app icon's pin and food cart, drawn part by part so each can animate.
///
/// Coordinates are the icon's 1024-unit artwork (docs/app_icon/make_icon.py).
class _MarkPainter extends CustomPainter {
  const _MarkPainter({
    required this.ring,
    required this.arrowHead,
    required this.cart,
    required this.speedLines,
    required this.awning,
  });

  /// Progress of each part, 0 to 1; a little over 1 gives a small overshoot.
  final double ring, arrowHead, cart, speedLines, awning;

  static const green = Color(0xFF0F3A26);
  static const orange = Color(0xFFE9741D);

  // The part of the icon artwork to show. It reaches past the arrow on the
  // right so the pin's point sits in the middle, right above the name.
  static const _box = Rect.fromLTRB(182, 205, 922, 824);
  static const markSize = Size(160, 160 * 619 / 740);

  static const _ringCentre = Offset(552, 466);
  static const _headBase = Offset(636.1, 729.7);

  /// Pin outline: starts at the gap on the right, goes over the top, down to
  /// the point, then turns into the arrow.
  static final PathMetric _ringPath =
      (Path()
            ..moveTo(729.7, 615.1)
            ..arcToPoint(
              const Offset(387.3, 629.4),
              radius: const Radius.circular(232),
              largeArc: true,
              clockwise: false,
            )
            ..lineTo(552, 795.4)
            ..lineTo(658, 712.6))
          .computeMetrics()
          .single;

  static final Path _arrowHead = Path()
    ..moveTo(716.5, 666.9)
    ..lineTo(676.1, 780.9)
    ..lineTo(596.1, 678.5)
    ..close();

  /// Speed lines: thin tip on the left, thick end tucked under the pin.
  static const _speedLines = [
    (
      tip: Offset(185.4, 582),
      top: Offset(351.1, 564.6),
      bottom: Offset(351.1, 599.4),
    ),
    (
      tip: Offset(250.4, 647),
      top: Offset(404.7, 631.3),
      bottom: Offset(404.7, 662.6),
    ),
    (
      tip: Offset(320, 709.6),
      top: Offset(466.9, 695.7),
      bottom: Offset(466.9, 723.5),
    ),
  ];

  // Cart parts below are in cart units (a ~100-unit box, scaled 3.35x).
  static final List<Path> _stripes = List.generate(5, (i) {
    final top0 = 19 + 12.4 * i, top1 = top0 + 12.4;
    final bottom0 = 11 + 15.6 * i, bottom1 = bottom0 + 15.6;
    return Path()
      ..moveTo(top0, 0)
      ..lineTo(top1, 0)
      ..lineTo(bottom1, 27)
      ..arcToPoint(Offset(bottom0, 27), radius: const Radius.circular(7.8))
      ..close();
  });

  static final Path _awningOutline = () {
    final path = Path()
      ..moveTo(89, 27)
      ..lineTo(81, 0)
      ..lineTo(19, 0)
      ..lineTo(11, 27)
      ..moveTo(89, 27);
    for (var i = 4; i >= 0; i--) {
      path.arcToPoint(
        Offset(11 + 15.6 * i, 27),
        radius: const Radius.circular(7.8),
      );
    }
    return path;
  }();

  static final _cartBody = RRect.fromLTRBR(
    14,
    59,
    88,
    82,
    const Radius.circular(3),
  );

  static final _greenFill = Paint()..color = green;
  static final _orangeFill = Paint()..color = orange;
  static final _whiteFill = Paint()..color = const Color(0xFFFFFFFF);
  static final _ringStroke = _stroke(54);
  static final _arrowHeadStroke = _stroke(14);
  static final _speedLineStroke = _stroke(3);
  static final _cartStroke = _stroke(4.6);
  static final _poleStroke = Paint()
    ..color = green
    ..strokeWidth = 4.2;
  static final _ledgeStroke = _stroke(5);

  static Paint _stroke(double width) => Paint()
    ..color = green
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / _box.width)
      ..translate(-_box.left, -_box.top);

    _paintSpeedLines(canvas);

    if (ring > 0) {
      canvas.drawPath(
        _ringPath.extractPath(0, _ringPath.length * ring),
        _ringStroke,
      );
    }

    if (arrowHead > 0) {
      canvas
        ..save()
        ..translate(_headBase.dx, _headBase.dy)
        ..scale(arrowHead)
        ..translate(-_headBase.dx, -_headBase.dy)
        ..drawPath(_arrowHead, _greenFill)
        ..drawPath(_arrowHead, _arrowHeadStroke)
        ..restore();
    }

    if (cart > 0) _paintCart(canvas);
  }

  void _paintSpeedLines(Canvas canvas) {
    for (var i = 0; i < _speedLines.length; i++) {
      // The lines shoot out one after another, top first.
      final t = Curves.easeOutCubic.transform(
        ((speedLines - 0.15 * i) / 0.7).clamp(0.0, 1.0),
      );
      if (t == 0) continue;

      final line = _speedLines[i];
      final tip = Offset.lerp(
        Offset.lerp(line.top, line.bottom, 0.5),
        line.tip,
        t,
      )!;
      final path = Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(line.top.dx, line.top.dy)
        ..lineTo(line.bottom.dx, line.bottom.dy)
        ..close();
      canvas
        ..drawPath(path, _greenFill)
        ..drawPath(path, _speedLineStroke);
    }
  }

  void _paintCart(Canvas canvas) {
    canvas
      ..save()
      // The cart rolls in from behind the left edge of the pin's circle.
      ..clipPath(
        Path()..addOval(Rect.fromCircle(center: _ringCentre, radius: 206)),
      )
      ..translate(387.85 - (1 - cart) * 360, 315.25)
      ..scale(3.35)
      // Poles first, so the awning covers their tops even while rolled up.
      ..drawLine(const Offset(22, 2), const Offset(22, 57), _poleStroke)
      ..drawLine(const Offset(78, 2), const Offset(78, 57), _poleStroke)
      // The awning unrolls downwards from its top edge.
      ..save()
      ..scale(1, 0.12 + 0.88 * awning);
    for (var i = 0; i < _stripes.length; i++) {
      canvas.drawPath(_stripes[i], i.isEven ? _orangeFill : _whiteFill);
    }
    canvas
      ..drawPath(_awningOutline, _cartStroke)
      ..restore()
      ..drawLine(const Offset(4, 57), const Offset(92, 57), _ledgeStroke)
      ..drawRRect(
        RRect.fromLTRBR(60, 46, 77, 57, const Radius.circular(1.5)),
        _greenFill,
      )
      ..drawRRect(
        RRect.fromLTRBR(65.5, 42.5, 71.5, 47, const Radius.circular(1)),
        _greenFill,
      )
      ..drawRRect(_cartBody, _orangeFill)
      ..drawRRect(_cartBody, _cartStroke);
    for (final x in const [31.0, 71.0]) {
      canvas
        ..drawCircle(Offset(x, 84), 9.5, _whiteFill)
        ..drawCircle(Offset(x, 84), 9.5, _cartStroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.ring != ring ||
      old.arrowHead != arrowHead ||
      old.cart != cart ||
      old.speedLines != speedLines ||
      old.awning != awning;
}
