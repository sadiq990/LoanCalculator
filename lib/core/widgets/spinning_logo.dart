import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The logo without its tile: the payment ring turns slowly around the
/// fixed % coin. Stays still when the user turns on Reduce Motion.
class SpinningLogo extends StatefulWidget {
  const SpinningLogo({super.key, this.size = 120});

  final double size;

  @override
  State<SpinningLogo> createState() => _SpinningLogoState();
}

class _SpinningLogoState extends State<SpinningLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RotationTransition(
              turns: _turn,
              child: SvgPicture.asset('assets/logo_ring.svg', width: size, height: size),
            ),
            SvgPicture.asset('assets/logo_coin.svg', width: size, height: size),
          ],
        ),
      ),
    );
  }
}
