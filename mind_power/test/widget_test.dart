import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_power/app/theme_state.dart';
import 'package:mind_power/utils/exercise_router.dart';

void main() {
  test('exercise router resolves every exercise key to a screen', () {
    const keys = <String>[
      'memory_sequence',
      'working_memory',
      'attention',
      'patterns',
      'logic',
      'processing',
      'arithmetic',
      'reaction_tap',
      'reaction_discrimination',
      'reaction_tracking',
      'eye_near_far',
      'eye_tracking',
    ];
    for (final key in keys) {
      expect(exerciseScreenFor(key), isNotNull, reason: 'missing screen for $key');
    }
    expect(exerciseScreenFor('unknown_key'), isNull);
  });

  test('every accent color resolves to a valid Color', () {
    for (final accent in AccentColor.values) {
      expect(accentColorOf(accent), isA<Color>());
    }
  });
}
