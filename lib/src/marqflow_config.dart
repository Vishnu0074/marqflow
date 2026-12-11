import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// Direction in which the marquee content travels.
enum MarqflowDirection {
  /// Scroll content towards the left.
  left,

  /// Scroll content towards the right.
  right,
}

/// Immutable configuration for a [Marqflow] animation.
///
/// Defaults intentionally match the original CharacterBasedMarquee widget:
/// 10 logical pixels per second, a 700 ms initial delay, a 900 ms pause after
/// each round, looping and repeating enabled, and a linear curve.
@immutable
class MarqflowConfig {
  /// Creates marquee configuration.
  const MarqflowConfig({
    this.velocity = 10,
    this.direction = MarqflowDirection.left,
    this.startDelay = const Duration(milliseconds: 700),
    this.pauseAfterRound = const Duration(milliseconds: 900),
    this.loop = true,
    this.count = 0,
    this.repeat = true,
    this.autoStart = true,
    this.curve = Curves.linear,
    this.textWidthInCharacters,
    this.gap = 32,
  })  : assert(velocity > 0, 'velocity must be greater than zero'),
        assert(count >= 0, 'count must not be negative'),
        assert(gap >= 0, 'gap must not be negative'),
        assert(
          textWidthInCharacters == null || textWidthInCharacters > 0,
          'textWidthInCharacters must be greater than zero',
        );

  /// Travel speed in logical pixels per second. Defaults to 10.
  final double velocity;

  /// Direction of travel. Defaults to [MarqflowDirection.left].
  final MarqflowDirection direction;

  /// Time to wait before the first animation starts. Defaults to 700 ms.
  final Duration startDelay;

  /// Time to wait after reaching an edge before another round. Defaults to 900 ms.
  final Duration pauseAfterRound;

  /// Whether the marquee should restart after reaching the end of a pass.
  ///
  /// When false, the marquee runs once and stays at the end. Defaults to true.
  final bool loop;

  /// Number of complete scrolling passes when [loop] is enabled.
  ///
  /// A value of 0 repeats indefinitely. Any positive value limits playback to
  /// that many complete passes. Defaults to 0 (infinite).
  final int count;

  /// Legacy compatibility switch for repeated rounds.
  ///
  /// Set this to false to prevent another pass regardless of [loop] and
  /// [count]. New code should use [loop] and [count]. Defaults to true.
  final bool repeat;

  /// Whether animation starts automatically after layout. Defaults to true.
  final bool autoStart;

  /// Curve applied to the scrolling animation. Defaults to [Curves.linear].
  final Curve curve;

  /// Optional approximate viewport width expressed in character units.
  ///
  /// This is a convenience for text-like content, not a measurement of the
  /// actual child. Omit it to use the available parent width.
  final int? textWidthInCharacters;

  /// Spacing between repeated copies of the child during continuous looping.
  ///
  /// Defaults to 32 logical pixels.
  final double gap;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarqflowConfig &&
          velocity == other.velocity &&
          direction == other.direction &&
          startDelay == other.startDelay &&
          pauseAfterRound == other.pauseAfterRound &&
          loop == other.loop &&
          count == other.count &&
          repeat == other.repeat &&
          autoStart == other.autoStart &&
          curve == other.curve &&
          textWidthInCharacters == other.textWidthInCharacters &&
          gap == other.gap;

  @override
  int get hashCode => Object.hash(
        velocity,
        direction,
        startDelay,
        pauseAfterRound,
        loop,
        count,
        repeat,
        autoStart,
        curve,
        textWidthInCharacters,
        gap,
      );
}
