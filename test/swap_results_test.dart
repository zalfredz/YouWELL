import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:youwell/application/wellness_controller.dart';
import 'package:youwell/features/sync/domain/cloud_progress.dart';

import 'support/sim.dart';

/// Habit Swap results as research data (phase 13): daily counts per
/// product only; the moments themselves stay on the phone.
void main() {
  Future<Sim> smokerWithMoments(List<String> outcomes) async {
    final sim = Sim();
    await sim.start(path: 'reduction');
    for (final (i, outcome) in outcomes.indexed) {
      sim.controller.recordHabitSwap(
        eventId: 'moment-$i',
        product: 'cigarette',
        trigger: 'after_meal',
        activity: 'walk',
        outcome: outcome,
      );
    }
    return sim;
  }

  test('Only counts leave the phone', () async {
    final sim = await smokerWithMoments(['skipped', 'skipped', 'used']);
    final payload = CloudProgress.project(sim.controller.export());
    expect(payload['swapResults'], [
      {
        'day': '2026-10-24',
        'type': 'rokok',
        'tried': 3,
        'skipped': 2,
        'used': 1,
      },
    ]);
    final text = jsonEncode(payload);
    for (final private in ['outcome', 'trigger', 'activity', 'eventId']) {
      expect(text, isNot(contains('"$private"')), reason: private);
    }
  });

  test('A wellness snapshot has no swapResults key at all', () async {
    final sim = Sim();
    await sim.start();
    expect(
      CloudProgress.project(sim.controller.export()),
      isNot(contains('swapResults')),
    );
  });

  test('A reinstalled phone keeps the cloud counts instead of zeros', () async {
    final sim = await smokerWithMoments(['skipped', 'used']);
    final cloud = CloudProgress.project(sim.controller.export());
    // A new phone: only the cloud copy, the moments arrive without outcomes.
    final restored = CloudProgress.apply(cloud, null);
    final again = CloudProgress.project(restored);
    expect(again['swapResults'], cloud['swapResults']);
  });
}
