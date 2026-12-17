# Flutter Dice

[![CI](https://github.com/AbenezerYBekele/Flutter-dice/actions/workflows/ci.yml/badge.svg)](https://github.com/AbenezerYBekele/Flutter-dice/actions/workflows/ci.yml)

A small Flutter app that rolls a pair of dice. Tap a die, press **Roll**, or **shake your phone**.

<p align="center">
  <img src="docs/screenshot.png" alt="Two dice showing 6 and 1, total 7" width="240"/>
</p>

## Features

- Rolls two six-sided dice and shows the total.
- Three ways to roll: tap either die, press the Roll button, or shake the device (accelerometer via [`sensors_plus`](https://pub.dev/packages/sensors_plus)).
- Spin animation and haptic feedback on every roll. The spin is skipped when the system "reduce motion" setting is on.
- Screen-reader labels on each die (for example, "Left die showing 3") and a live-updating total.
- Runs on Android, iOS and web. Shake needs a device with an accelerometer; on other platforms the sensor is ignored and tapping still works.

## Architecture

```
lib/
  main.dart               entry point
  app.dart                MaterialApp and theme
  dice/
    dice_roller.dart      pure logic: DiceRoller, DiceRoll (no Flutter imports)
    shake_detector.dart   pure logic: turns accelerometer readings into shake events
    dice_face.dart        a single die widget
    dice_page.dart        the screen: wiring, animation, haptics, sensor subscription
test/dice/                unit tests for the logic, widget tests for the screen
```

The rolling and shake logic are plain Dart classes with injectable dependencies (a `Random`, a clock, a sensor stream), so they are tested deterministically without a device. The screen takes the same dependencies as constructor parameters.

## Getting started

Requires a recent stable [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3.14 or newer).

```bash
git clone https://github.com/AbenezerYBekele/Flutter-dice.git
cd Flutter-dice
flutter pub get
flutter run
```

## Development

```bash
flutter analyze                                   # static analysis (flutter_lints)
flutter test                                      # unit and widget tests
dart format --output=none --set-exit-if-changed . # formatting check
```

GitHub Actions runs formatting, analysis, tests and a web build on every push and pull request.

## License

[MIT](LICENSE)
