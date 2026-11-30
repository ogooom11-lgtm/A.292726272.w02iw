import 'package:flutter/material.dart';

import '../screens/exercises/arithmetic_screen.dart';
import '../screens/exercises/attention_screen.dart';
import '../screens/exercises/eye_near_far_screen.dart';
import '../screens/exercises/eye_tracking_screen.dart';
import '../screens/exercises/logic_screen.dart';
import '../screens/exercises/memory_sequence_screen.dart';
import '../screens/exercises/patterns_screen.dart';
import '../screens/exercises/processing_screen.dart';
import '../screens/exercises/reaction_discrimination_screen.dart';
import '../screens/exercises/reaction_tap_screen.dart';
import '../screens/exercises/reaction_tracking_screen.dart';
import '../screens/exercises/working_memory_screen.dart';

/// خريطة Route كل تمرين إلى صفحته.
Widget? exerciseScreenFor(String key) {
  switch (key) {
    case 'memory_sequence':
      return const MemorySequenceScreen();
    case 'working_memory':
      return const WorkingMemoryScreen();
    case 'attention':
      return const AttentionScreen();
    case 'patterns':
      return const PatternsScreen();
    case 'logic':
      return const LogicScreen();
    case 'processing':
      return const ProcessingScreen();
    case 'arithmetic':
      return const ArithmeticScreen();
    case 'reaction_tap':
      return const ReactionTapScreen();
    case 'reaction_discrimination':
      return const ReactionDiscriminationScreen();
    case 'reaction_tracking':
      return const ReactionTrackingScreen();
    case 'eye_near_far':
      return const EyeNearFarScreen();
    case 'eye_tracking':
      return const EyeTrackingScreen();
    default:
      return null;
  }
}
