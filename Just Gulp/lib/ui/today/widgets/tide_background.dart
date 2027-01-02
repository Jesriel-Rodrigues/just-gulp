import 'dart:math';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';

/// The part of the screen under water, for a [progress] from 0 to 1. Some water
/// always shows, and the goal leaves room for the title.
double waterHeight(double progress) => lerpDouble(0.06, 0.92, progress)!;

/// Water that rises behind the content as the day's goal gets closer.
class TideBackground extends StatefulWidget {
  const TideBackground({super.key, required this.progress});

  final double progress;

  @override
  State<TideBackground> createState() => TideBackgroundState();
}

class TideBackgroundState extends State<TideBackground>
    with TickerProviderStateMixin {
  late final _waves = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  late final _rise = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
    value: 1,
  );
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
    value: 1,
  );
  late var _from = widget.progress;

  /// How agitated the water is after a drink, from 1 down to 0.
  @visibleForTesting
  double get shake =>
      _shake.isCompleted ? 0 : pow(1 - _shake.value, 2).toDouble();

  double get _progress => lerpDouble(
    _from,
    widget.progress,
    Curves.easeInOutCubic.transform(_rise.value),
  )!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (prefersStillness(context)) {
      _waves.stop();
    } else if (!_waves.isAnimating) {
      _waves.repeat();
    }
  }

  @override
  void didUpdateWidget(TideBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.progress == oldWidget.progress) return;
    _from = lerpDouble(
      _from,
      oldWidget.progress,
      Curves.easeInOutCubic.transform(_rise.value),
    )!;
    if (prefersStillness(context)) {
      _rise.value = 1;
      _shake.value = 1;
    } else {
      _rise.forward(from: 0);
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _waves.dispose();
    _rise.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _TidePainter(this, Theme.of(context).extension<TideColors>()!),
    ),
  );
}

class _TidePainter extends CustomPainter {
  _TidePainter(this._tide, this._colors)
    : super(
        repaint: Listenable.merge([_tide._waves, _tide._rise, _tide._shake]),
      );

  final TideBackgroundState _tide;
  final TideColors _colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.06),
      size.width * 0.2,
      Paint()..color = _colors.sun,
    );
    final top = size.height * (1 - waterHeight(_tide._progress));
    // Whole turns only, so the loop has no visible seam.
    final turn = _tide._waves.value * 2 * pi;
    final shake = _tide.shake;
    final sway = sin(_tide._shake.value * 7 * pi) * shake;
    _drawWave(
      canvas,
      size,
      top - 10,
      1.1,
      sway * 2 - turn * 2,
      12 + 16 * shake,
      _colors.back,
    );
    _drawWave(
      canvas,
      size,
      top,
      0.9,
      turn * 3 - sway * 2,
      9 + 20 * shake,
      _colors.front,
    );
  }

  void _drawWave(
    Canvas canvas,
    Size size,
    double top,
    double waves,
    double phase,
    double height,
    Color color,
  ) {
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width + 4; x += 4) {
      final angle = x / size.width * waves * 2 * pi + phase;
      path.lineTo(x, top + sin(angle) * height);
    }
    path
      ..lineTo(size.width + 4, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TidePainter oldDelegate) =>
      oldDelegate._colors != _colors;
}
