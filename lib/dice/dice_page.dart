import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'dice_face.dart';
import 'dice_roller.dart';
import 'shake_detector.dart';

/// Main screen: two dice that roll on tap, on the Roll button, or on shake.
class DicePage extends StatefulWidget {
  const DicePage({
    super.key,
    this.roller,
    this.accelerometer,
    this.shakeDetector,
  });

  /// Injectable for tests; defaults to a real random roller.
  final DiceRoller? roller;

  /// Injectable for tests; defaults to the device accelerometer.
  final Stream<AccelerometerEvent>? accelerometer;

  /// Injectable for tests; defaults to a standard detector.
  final ShakeDetector? shakeDetector;

  @override
  State<DicePage> createState() => _DicePageState();
}

class _DicePageState extends State<DicePage>
    with SingleTickerProviderStateMixin {
  static const _rollDuration = Duration(milliseconds: 600);

  late final DiceRoller _roller = widget.roller ?? DiceRoller();
  late final ShakeDetector _shake = widget.shakeDetector ?? ShakeDetector();
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: _rollDuration,
  );
  StreamSubscription<AccelerometerEvent>? _shakeSub;

  DiceRoll _current = const DiceRoll(1, 1);

  @override
  void initState() {
    super.initState();
    final stream = widget.accelerometer ?? accelerometerEventStream();
    _shakeSub = stream.listen(
      (e) {
        if (_shake.onReading(e.x, e.y, e.z)) _rollDice();
      },
      // Platforms without an accelerometer (desktop, most browsers) still
      // work through taps; ignore the sensor error instead of crashing.
      onError: (Object _) {},
    );
  }

  @override
  void dispose() {
    _shakeSub?.cancel();
    _spin.dispose();
    super.dispose();
  }

  void _rollDice() {
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() => _current = _roller.roll());

    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (!reduceMotion) _spin.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Dice')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AnimatedBuilder(
                animation: _spin,
                builder: (context, child) {
                  final t = Curves.easeOutBack.transform(_spin.value);
                  return Transform.rotate(
                    key: const ValueKey('dice-spin'),
                    angle: (1 - t) * 2 * 3.14159265,
                    child: child,
                  );
                },
                child: Row(
                  children: [
                    Expanded(child: _tappableDie(_current.left, 'Left')),
                    Expanded(child: _tappableDie(_current.right, 'Right')),
                  ],
                ),
              ),
            ),
            Semantics(
              liveRegion: true,
              child: Text(
                'Total: ${_current.total}',
                style: theme.textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the dice or shake your device',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _rollDice,
              icon: const Icon(Icons.casino),
              label: const Text('Roll'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _tappableDie(int value, String side) {
    return InkResponse(
      onTap: _rollDice,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DiceFace(value: value, side: side),
      ),
    );
  }
}
