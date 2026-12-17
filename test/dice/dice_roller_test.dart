import 'dart:math';

import 'package:flutter_dice/dice/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

/// Returns a fixed sequence of values from nextInt, ignoring the bound.
class _ScriptedRandom implements Random {
  _ScriptedRandom(this._values);
  final List<int> _values;
  int _i = 0;

  @override
  int nextInt(int max) => _values[_i++ % _values.length];

  @override
  bool nextBool() => throw UnimplementedError();
  @override
  double nextDouble() => throw UnimplementedError();
}

void main() {
  group('DiceRoller', () {
    test('maps the random source onto faces 1..6', () {
      final roller = DiceRoller(_ScriptedRandom([0, 5, 2, 3]));
      expect(roller.roll(), const DiceRoll(1, 6));
      expect(roller.roll(), const DiceRoll(3, 4));
    });

    test('every roll stays within 1..6 and all faces appear', () {
      final roller = DiceRoller(Random(42));
      final seen = <int>{};
      for (var i = 0; i < 1000; i++) {
        final die = roller.rollOne();
        expect(die, inInclusiveRange(1, 6));
        seen.add(die);
      }
      expect(seen, {1, 2, 3, 4, 5, 6});
    });

    test('same seed gives the same sequence', () {
      final a = DiceRoller(Random(7));
      final b = DiceRoller(Random(7));
      expect(
        [for (var i = 0; i < 20; i++) a.roll()],
        [for (var i = 0; i < 20; i++) b.roll()],
      );
    });
  });

  group('DiceRoll', () {
    test('total is the sum of both dice', () {
      expect(const DiceRoll(2, 5).total, 7);
    });

    test('has value equality', () {
      expect(const DiceRoll(3, 4), const DiceRoll(3, 4));
      expect(const DiceRoll(3, 4), isNot(const DiceRoll(4, 3)));
    });
  });
}
