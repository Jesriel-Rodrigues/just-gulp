import 'dart:math';

import 'volume.dart';

/// How much of the goal was drunk, from 0 to 1.
double goalProgress(int totalMl, int goalMl) => min(totalMl / goalMl, 1);

String goalLabel(int totalMl, int goalMl) => totalMl >= goalMl
    ? 'Meta batida!'
    : 'faltam ${formatVolume(goalMl - totalMl)}';
