import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// How big a moment is. Bigger moments get stronger haptics and sound.
enum RewardLevel {
  /// One step toward a multi-check-in habit.
  small,

  /// A habit done for the day.
  medium,

  /// The whole day done, or a challenge finished.
  big,
}

/// Haptic and sound feedback for check-ins. Visual rewards live in the UI.
abstract final class RewardFeedback {
  static AudioPlayer? _chime;
  static AudioPlayer? _success;

  static Future<void> play(
    RewardLevel level, {
    required bool sound,
    required bool haptics,
  }) async {
    if (haptics) _haptic(level);
    if (sound) await _sound(level);
  }

  static void _haptic(RewardLevel level) {
    switch (level) {
      case RewardLevel.small:
        HapticFeedback.selectionClick();
      case RewardLevel.medium:
        HapticFeedback.mediumImpact();
      case RewardLevel.big:
        // A double "thump" so a big win feels different from a normal one.
        HapticFeedback.heavyImpact();
        Future.delayed(
          const Duration(milliseconds: 140),
          HapticFeedback.heavyImpact,
        );
    }
  }

  static Future<void> _sound(RewardLevel level) async {
    try {
      if (level == RewardLevel.big) {
        final player = _success ??= AudioPlayer();
        await player.stop();
        await player.play(AssetSource('sounds/success.wav'));
      } else {
        final player = _chime ??= AudioPlayer();
        await player.stop();
        await player.play(
          AssetSource('sounds/chime.wav'),
          volume: level == RewardLevel.small ? 0.45 : 0.9,
        );
      }
    } catch (e) {
      // Sound is a nice-to-have: never let it break a check-in.
      debugPrint('Could not play reward sound: $e');
    }
  }
}
