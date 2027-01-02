import 'package:flutter/widgets.dart';

/// Whether the phone asks for no animations. Android and iPhone each have a
/// setting of their own for it.
bool prefersStillness(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    MediaQuery.reduceMotionOf(context);
