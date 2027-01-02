import 'goal.dart';
import 'volume.dart';

/// How the droplet on the today screen feels. Drinking little makes it sleepy,
/// never sad.
enum DropletMood { asleep, waking, content, excited, partying }

DropletMood dropletMood(int totalMl, int goalMl, Measure measure) {
  if (goalReached(totalMl, goalMl, measure)) return DropletMood.partying;
  if (totalMl <= 0) return DropletMood.asleep;
  return switch (goalProgress(totalMl, goalMl)) {
    < 1 / 3 => DropletMood.waking,
    < 2 / 3 => DropletMood.content,
    _ => DropletMood.excited,
  };
}
