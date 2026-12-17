import 'package:material_ui/material_ui.dart';

/// One die, drawn from the bundled face images.
class DiceFace extends StatelessWidget {
  const DiceFace({super.key, required this.value, required this.side});

  final int value;
  final String side;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$side die showing $value',
      image: true,
      child: ExcludeSemantics(
        child: Image.asset(
          'assets/images/dice$value.png',
          key: ValueKey('$side-die-$value'),
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
