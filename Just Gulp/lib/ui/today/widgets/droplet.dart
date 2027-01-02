import 'dart:math';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../domain/droplet_mood.dart';
import '../../../domain/goal.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/app_texts.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';

/// The character of the today screen. It fills up as the day's goal gets closer
/// and jumps at every drink.
class Droplet extends StatefulWidget {
  const Droplet({super.key, required this.totalMl, required this.goalMl});

  static const size = Size(120, 132);

  final int totalMl;
  final int goalMl;

  @override
  State<Droplet> createState() => DropletState();
}

class DropletState extends State<Droplet> with TickerProviderStateMixin {
  /// Every movement of the painter makes whole turns in it, so that the loop has
  /// no visible seam.
  late final _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  late final _fill = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
    value: 1,
  );
  late final _jump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    value: 1,
  );
  late var _from = _progressOf(widget);

  @visibleForTesting
  bool get jumping => _jump.isAnimating;

  static double _progressOf(Droplet droplet) =>
      goalProgress(droplet.totalMl, droplet.goalMl);

  double _filledUpTo(double progress) => lerpDouble(
    _from,
    progress,
    Curves.easeInOutCubic.transform(_fill.value),
  )!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (prefersStillness(context)) {
      _idle.value = 0;
      _fill.value = 1;
      _jump.value = 1;
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
  }

  @override
  void didUpdateWidget(Droplet oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = _progressOf(oldWidget);
    final still = prefersStillness(context);
    if (_progressOf(widget) != before) {
      _from = _filledUpTo(before);
      still ? _fill.value = 1 : _fill.forward(from: 0);
    }
    if (widget.totalMl > oldWidget.totalMl && !still) _jump.forward(from: 0);
  }

  @override
  void dispose() {
    _idle.dispose();
    _fill.dispose();
    _jump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mood = dropletMood(
      widget.totalMl,
      widget.goalMl,
      context.texts.measure,
    );
    return Semantics(
      // Otherwise the total below it would be read as part of the image.
      container: true,
      image: true,
      label: _labelOf(mood, context.l10n),
      child: RepaintBoundary(
        child: CustomPaint(
          size: Droplet.size,
          painter: _DropletPainter(
            this,
            mood,
            _progressOf(widget),
            Theme.of(context).extension<DropletColors>()!,
          ),
        ),
      ),
    );
  }
}

String _labelOf(DropletMood mood, AppLocalizations l10n) => switch (mood) {
  DropletMood.asleep => l10n.dropletAsleep,
  DropletMood.waking => l10n.dropletWaking,
  DropletMood.content => l10n.dropletContent,
  DropletMood.excited => l10n.dropletExcited,
  DropletMood.partying => l10n.dropletPartying,
};

/// Where the water of the droplet starts, for a [progress] from 0 to 1. Some
/// always shows, and every drink makes it rise.
@visibleForTesting
double dropletWaterTop(double progress) => lerpDouble(112, 24, progress)!;

/// Draws on a canvas of [Droplet.size].
class _DropletPainter extends CustomPainter {
  _DropletPainter(this._droplet, this._mood, this._progress, this._colors)
    : super(
        repaint: Listenable.merge([
          _droplet._idle,
          _droplet._fill,
          _droplet._jump,
        ]),
      );

  final DropletState _droplet;
  final DropletMood _mood;
  final double _progress;
  final DropletColors _colors;

  static const _feet = Offset(60, 128);
  static const _eyesY = 77.0;

  static final _body = Path()
    ..moveTo(60, 8)
    ..cubicTo(66, 28, 104, 54, 104, 86)
    ..cubicTo(104, 112, 84, 128, 60, 128)
    ..cubicTo(36, 128, 16, 112, 16, 86)
    ..cubicTo(16, 54, 54, 28, 60, 8)
    ..close();

  static final _jumpHeight = TweenSequence([
    TweenSequenceItem(tween: ConstantTween(0.0), weight: 18),
    TweenSequenceItem(tween: _eased(0, -24, Curves.easeOut), weight: 27),
    TweenSequenceItem(tween: _eased(-24, 0, Curves.easeIn), weight: 30),
    TweenSequenceItem(tween: ConstantTween(0.0), weight: 25),
  ]);

  /// How much wider, and shorter, it gets before and after the jump.
  static final _jumpSquash = TweenSequence([
    TweenSequenceItem(tween: _eased(0, 0.14, Curves.easeOut), weight: 18),
    TweenSequenceItem(tween: _eased(0.14, -0.07, Curves.easeOut), weight: 27),
    TweenSequenceItem(tween: _eased(-0.07, 0.08, Curves.easeIn), weight: 30),
    TweenSequenceItem(tween: _eased(0.08, 0, Curves.easeOut), weight: 25),
  ]);

  static Animatable<double> _eased(double from, double to, Curve curve) =>
      Tween(begin: from, end: to).chain(CurveTween(curve: curve));

  /// Where the idle loop is, in one that repeats [times] in it.
  double _loop(int times, [double delay = 0]) =>
      (_droplet._idle.value * times + 1 - delay) % 1;

  double _swing(int times, [double delay = 0]) =>
      sin(_loop(times, delay) * 2 * pi);

  Paint _line(double width) => Paint()
    ..color = _colors.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final jump = _droplet._jump.value;
    final squash =
        _jumpSquash.transform(jump) +
        0.015 * _swing(_mood == DropletMood.asleep ? 2 : 4);
    canvas.save();
    canvas.translate(_feet.dx, _feet.dy + _jumpHeight.transform(jump));
    if (_mood == DropletMood.partying) {
      final sway = _swing(12);
      canvas.translate(0, -3 * sway.abs());
      canvas.rotate(sway * 5 * pi / 180);
    }
    canvas.scale(1 + squash, 1 - squash);
    canvas.translate(-_feet.dx, -_feet.dy);
    _drawBody(canvas);
    _drawFace(canvas);
    canvas.restore();

    switch (_mood) {
      case DropletMood.asleep:
        _drawZ(canvas, const Offset(92, 26), 8, 0);
        _drawZ(canvas, const Offset(104, 10), 11, 0.4);
      case DropletMood.partying:
        _drawStar(canvas, const Offset(14, 37), 0);
        _drawStar(canvas, const Offset(106, 29), 0.5);
      case _:
    }
  }

  void _drawBody(Canvas canvas) {
    canvas.drawPath(_body, Paint()..color = _colors.empty);
    canvas.save();
    canvas.clipPath(_body);
    final top = dropletWaterTop(_droplet._filledUpTo(_progress));
    final turn = _loop(4) * 2 * pi;
    final water = Path()..moveTo(0, 140);
    for (var x = 0.0; x <= 120; x += 4) {
      water.lineTo(x, top + 3 * sin(x / 60 * pi + turn));
    }
    water
      ..lineTo(120, 140)
      ..close();
    canvas.drawPath(water, Paint()..color = _colors.water);
    canvas.restore();
    canvas.drawPath(_body, _line(3.5));
    canvas.drawPath(
      Path()
        ..moveTo(30, 70)
        ..quadraticBezierTo(34, 56, 44, 47),
      _line(5)..color = _colors.shine,
    );
  }

  void _drawFace(Canvas canvas) {
    for (final x in const [42.0, 78.0]) {
      switch (_mood) {
        case DropletMood.asleep:
          _drawClosedEye(canvas, x, 7);
        case DropletMood.waking:
          _drawOpenEye(canvas, x, 5);
        case DropletMood.content:
          _drawOpenEye(canvas, x, 6.5);
        case DropletMood.excited:
          _drawOpenEye(canvas, x, 8);
        case DropletMood.partying:
          _drawClosedEye(canvas, x, -9);
      }
    }
    if (_mood.index >= DropletMood.content.index) {
      for (final x in const [31.0, 89.0]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, 90), width: 12, height: 8),
          Paint()..color = _colors.cheek,
        );
      }
    }
    _drawMouth(canvas);
  }

  /// [bend] is how far down the middle goes.
  void _drawClosedEye(Canvas canvas, double x, double bend) => canvas.drawPath(
    Path()
      ..moveTo(x - 7, _eyesY + 1)
      ..relativeQuadraticBezierTo(7, bend, 14, 0),
    _line(4),
  );

  void _drawOpenEye(Canvas canvas, double x, double radius) {
    // Blinks at the end of each of its loops.
    final blink = _loop(3);
    final open = blink < 0.94 ? 1.0 : max(0.1, (blink - 0.97).abs() / 0.03);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, _eyesY),
        width: radius * 2,
        height: radius * 2 * open,
      ),
      Paint()..color = _colors.ink,
    );
    if (open < 1) return;
    canvas.drawCircle(
      Offset(x + 2, _eyesY - radius / 2.6),
      radius / 3,
      Paint()..color = Colors.white,
    );
  }

  void _drawMouth(Canvas canvas) {
    final ink = Paint()..color = _colors.ink;
    switch (_mood) {
      case DropletMood.asleep:
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(60, 97), width: 8, height: 6),
          ink,
        );
      case DropletMood.waking:
        canvas.drawLine(const Offset(54, 96), const Offset(66, 96), _line(3.6));
      case DropletMood.content:
        canvas.drawPath(
          Path()
            ..moveTo(51, 94)
            ..relativeQuadraticBezierTo(9, 9, 18, 0),
          _line(3.6),
        );
      case DropletMood.excited:
        canvas.drawPath(_openMouth(49, 93, 11, 14), ink);
      case DropletMood.partying:
        final mouth = _openMouth(47, 91, 13, 19);
        canvas.drawPath(mouth, ink);
        canvas.save();
        canvas.clipPath(mouth);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(60, 109), width: 16, height: 12),
          Paint()..color = _colors.tongue,
        );
        canvas.restore();
    }
  }

  Path _openMouth(double left, double top, double half, double height) => Path()
    ..moveTo(left, top)
    ..relativeLineTo(half * 2, 0)
    ..relativeQuadraticBezierTo(-2, height, -half, height)
    ..relativeQuadraticBezierTo(2 - half, 0, -half, -height)
    ..close();

  void _drawZ(Canvas canvas, Offset at, double side, double delay) {
    final time = _loop(4, delay);
    final shown = time < 0.2 ? time / 0.2 : (1 - time) / 0.8;
    // Standing still, they would be caught while invisible.
    final strength = _droplet._idle.isAnimating ? shown : 1.0;
    final move = _droplet._idle.isAnimating ? time : 0.0;
    canvas.drawPath(
      Path()
        ..moveTo(at.dx + 8 * move, at.dy - 12 * move)
        ..relativeLineTo(side, 0)
        ..relativeLineTo(-side, side)
        ..relativeLineTo(side, 0),
      _line(3)..color = _colors.sleep.withValues(alpha: 0.8 * strength),
    );
  }

  void _drawStar(Canvas canvas, Offset center, double delay) {
    final strength = 0.6 + 0.4 * _swing(6, delay);
    final star = Path();
    for (var point = 0; point < 8; point++) {
      final offset =
          center +
          Offset.fromDirection(point * pi / 4, point.isEven ? 11 : 4.2) *
              (0.8 + 0.2 * strength);
      point == 0
          ? star.moveTo(offset.dx, offset.dy)
          : star.lineTo(offset.dx, offset.dy);
    }
    star.close();
    canvas.drawPath(
      star,
      Paint()..color = _colors.star.withValues(alpha: strength),
    );
    canvas.drawPath(
      star,
      _line(1.5)..color = _colors.ink.withValues(alpha: strength),
    );
  }

  @override
  bool shouldRepaint(_DropletPainter oldDelegate) =>
      oldDelegate._mood != _mood ||
      oldDelegate._progress != _progress ||
      oldDelegate._colors != _colors;
}
