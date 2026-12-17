import 'dart:math';

/// Decides whether a stream of accelerometer readings amounts to a shake.
///
/// A reading counts as a shake when the total acceleration exceeds
/// [thresholdG] times gravity. Further shakes are ignored for [cooldown] so
/// that one physical shake triggers exactly one roll.
class ShakeDetector {
  ShakeDetector({
    this.thresholdG = 2.7,
    this.cooldown = const Duration(milliseconds: 800),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const double _gravity = 9.80665; // m/s²

  final double thresholdG;
  final Duration cooldown;
  final DateTime Function() _clock;

  DateTime? _lastShake;

  /// Feeds one accelerometer reading (m/s², including gravity).
  /// Returns true if this reading should trigger a roll.
  bool onReading(double x, double y, double z) {
    final gForce = sqrt(x * x + y * y + z * z) / _gravity;
    if (gForce < thresholdG) return false;

    final now = _clock();
    final last = _lastShake;
    if (last != null && now.difference(last) < cooldown) return false;

    _lastShake = now;
    return true;
  }
}
