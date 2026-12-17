import 'dart:async';
import 'dart:math';

import 'package:flutter_dice/app.dart';
import 'package:flutter_dice/dice/dice_page.dart';
import 'package:flutter_dice/dice/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';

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

AccelerometerEvent _reading(double x, double y, double z) =>
    AccelerometerEvent(x, y, z, DateTime.now());

void main() {
  late StreamController<AccelerometerEvent> sensor;

  setUp(() => sensor = StreamController<AccelerometerEvent>());
  tearDown(() => sensor.close());

  Future<void> pumpPage(WidgetTester tester, List<int> script) {
    return tester.pumpWidget(
      MaterialApp(
        home: DicePage(
          // Script values are 0-based indices; faces are index + 1.
          roller: DiceRoller(_ScriptedRandom(script)),
          accelerometer: sensor.stream,
        ),
      ),
    );
  }

  testWidgets('starts showing 1 and 1 with a total of 2', (tester) async {
    await pumpPage(tester, [2, 3]);

    expect(find.bySemanticsLabel('Left die showing 1'), findsOneWidget);
    expect(find.bySemanticsLabel('Right die showing 1'), findsOneWidget);
    expect(find.text('Total: 2'), findsOneWidget);
  });

  testWidgets('Roll button shows the new faces and total', (tester) async {
    await pumpPage(tester, [2, 3]); // faces 3 and 4

    await tester.tap(find.text('Roll'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Left die showing 3'), findsOneWidget);
    expect(find.bySemanticsLabel('Right die showing 4'), findsOneWidget);
    expect(find.text('Total: 7'), findsOneWidget);
  });

  testWidgets('tapping either die rolls both dice', (tester) async {
    await pumpPage(tester, [0, 5]); // faces 1 and 6

    await tester.tap(find.byType(InkResponse).first);
    await tester.pumpAndSettle();

    expect(find.text('Total: 7'), findsOneWidget);
    expect(find.bySemanticsLabel('Right die showing 6'), findsOneWidget);
  });

  testWidgets('a shake rolls the dice', (tester) async {
    await pumpPage(tester, [4, 4]); // faces 5 and 5

    sensor.add(_reading(25, 10, 10));
    await tester.pumpAndSettle();

    expect(find.text('Total: 10'), findsOneWidget);
  });

  testWidgets('gentle movement does not roll', (tester) async {
    await pumpPage(tester, [4, 4]);

    sensor.add(_reading(0, 0, 9.8));
    await tester.pumpAndSettle();

    expect(find.text('Total: 2'), findsOneWidget);
  });

  testWidgets('a sensor error does not crash the page', (tester) async {
    await pumpPage(tester, [4, 4]);

    sensor.addError(StateError('no accelerometer'));
    await tester.pumpAndSettle();

    expect(find.text('Total: 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  double spinSine(WidgetTester tester) {
    final spin = tester.widget<Transform>(
      find.byKey(const ValueKey('dice-spin')),
    );
    return spin.transform.storage[1]; // sin(angle) of the rotation
  }

  testWidgets('spins while rolling by default', (tester) async {
    await pumpPage(tester, [1, 1]);

    await tester.tap(find.text('Roll'));
    await tester.pump(); // the animation ticker starts on this frame
    await tester.pump(const Duration(milliseconds: 150));

    expect(spinSine(tester).abs(), greaterThan(0.01));

    await tester.pumpAndSettle();
    expect(spinSine(tester).abs(), lessThan(0.001));
  });

  testWidgets('skips the spin when the system asks for reduced motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await pumpPage(tester, [1, 1]); // faces 2 and 2

    await tester.tap(find.text('Roll'));
    await tester.pump(); // the animation ticker starts on this frame
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('Total: 4'), findsOneWidget);
    expect(spinSine(tester).abs(), lessThan(0.001));
  });

  testWidgets('DiceApp builds the dice screen', (tester) async {
    await tester.pumpWidget(DiceApp(accelerometer: sensor.stream));
    expect(find.byType(DicePage), findsOneWidget);
    expect(find.text('Dice'), findsOneWidget);
  });
}
