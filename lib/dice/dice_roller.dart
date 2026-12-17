import 'dart:math';

/// The result of rolling two six-sided dice.
class DiceRoll {
  const DiceRoll(this.left, this.right);

  final int left;
  final int right;

  int get total => left + right;

  @override
  bool operator ==(Object other) =>
      other is DiceRoll && other.left == left && other.right == right;

  @override
  int get hashCode => Object.hash(left, right);

  @override
  String toString() => 'DiceRoll($left, $right)';
}

/// Pure dice logic with no Flutter dependency.
///
/// Pass a seeded [Random] to make rolls deterministic in tests.
class DiceRoller {
  DiceRoller([Random? random]) : _random = random ?? Random();

  static const int sides = 6;

  final Random _random;

  /// Rolls a single die: a value from 1 to [sides].
  int rollOne() => _random.nextInt(sides) + 1;

  /// Rolls a pair of dice.
  DiceRoll roll() => DiceRoll(rollOne(), rollOne());
}
