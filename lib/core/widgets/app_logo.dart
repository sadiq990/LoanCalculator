import 'package:flutter/widgets.dart';

/// The app icon (assets/icon.png) with iOS-style rounded corners.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.225),
      child: Image.asset(
        'assets/icon.png',
        width: size,
        height: size,
        cacheWidth: (size * 3).round(),
        excludeFromSemantics: true,
      ),
    );
  }
}
