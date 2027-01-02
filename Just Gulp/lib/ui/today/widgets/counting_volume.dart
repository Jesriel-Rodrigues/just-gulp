import 'package:flutter/widgets.dart';

import '../../../l10n/app_texts.dart';
import '../../core/motion.dart';

/// An amount that counts up, or down, to its new value.
class CountingVolume extends StatelessWidget {
  const CountingVolume(this.ml, {super.key, this.style});

  final int ml;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: IntTween(end: ml),
    duration: prefersStillness(context)
        ? Duration.zero
        : const Duration(milliseconds: 900),
    curve: Curves.easeOutCubic,
    builder: (context, shown, _) => Text(
      context.texts.volume(shown),
      style: style,
      // Screen readers get the total, not the numbers in between.
      semanticsLabel: context.texts.volume(ml),
    ),
  );
}
