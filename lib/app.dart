import 'package:material_ui/material_ui.dart';

import 'package:sensors_plus/sensors_plus.dart';

import 'dice/dice_page.dart';

/// Root widget: theme and top-level navigation.
class DiceApp extends StatelessWidget {
  const DiceApp({super.key, this.accelerometer});

  /// Overrides the device accelerometer (used by tests).
  final Stream<AccelerometerEvent>? accelerometer;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dice',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.lightBlue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: DicePage(accelerometer: accelerometer),
    );
  }
}
