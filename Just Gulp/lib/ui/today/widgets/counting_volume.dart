import 'package:flutter/widgets.dart';

import '../../../domain/volume.dart';

/// An amount that counts up, or down, to its new value.
class CountingVolume extends StatelessWidget {
  const CountingVolume(this.ml, {super.key, this.style});

  final int ml;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: IntTween(end: ml),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 900),
    curve: Curves.easeOutCubic,
    builder: (_, shown, _) => Text(
      formatVolume(shown),
      style: style,
      // Screen readers get the total, not the numbers in between.
      semanticsLabel: formatVolume(ml),
    ),
  );
}
