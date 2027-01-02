import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Makes a button feel pressed: it shrinks under the finger, springs back and
/// gives a short vibration.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.onPressed, required this.builder});

  final VoidCallback onPressed;

  /// Builds the button with the callback it must use as its `onPressed`.
  final Widget Function(VoidCallback onPressed) builder;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 90),
    reverseDuration: const Duration(milliseconds: 180),
  );
  late final _scale = Tween(begin: 1.0, end: 0.92).animate(
    CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeInBack,
    ),
  );
  var _held = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status.isCompleted && !_held) _controller.reverse();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _press() {
    _held = true;
    if (!prefersStillness(context)) _controller.forward();
  }

  /// A quick tap ends before the shrink does, so that one is reversed by the
  /// status listener instead.
  void _release() {
    _held = false;
    if (_controller.isCompleted) _controller.reverse();
  }

  void _handlePressed() {
    HapticFeedback.lightImpact();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _press(),
    onPointerUp: (_) => _release(),
    onPointerCancel: (_) => _release(),
    child: ScaleTransition(
      scale: _scale,
      child: widget.builder(_handlePressed),
    ),
  );
}
