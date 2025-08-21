import 'package:flutter/material.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
    final bool isNight;

  // THE FIX: `const` is removed from the constructor.
 const AppBackground({
    Key? key,
    required this.child,
    this.isNight = false, // Default to daytime if not specified
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Container(
      // This can remain const because its properties are fixed.
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFE082),
            Color(0xFFFFB74D),
            Color(0xFFFF9800),
          ],
        ),
      ),
      child: child,
    );
  }
}