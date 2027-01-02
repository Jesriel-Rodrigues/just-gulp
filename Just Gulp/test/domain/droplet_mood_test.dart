import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/droplet_mood.dart';
import 'package:just_gulp/domain/volume.dart';

void main() {
  DropletMood at(int totalMl) => dropletMood(totalMl, 1800, Measure.metric);

  test('wakes up with the first drink and parties at the goal', () {
    expect(at(0), DropletMood.asleep);
    expect(at(50), DropletMood.waking);
    expect(at(599), DropletMood.waking);
    expect(at(600), DropletMood.content);
    expect(at(1199), DropletMood.content);
    expect(at(1200), DropletMood.excited);
    expect(at(1750), DropletMood.excited);
    expect(at(1800), DropletMood.partying);
    expect(at(3000), DropletMood.partying);
  });
}
