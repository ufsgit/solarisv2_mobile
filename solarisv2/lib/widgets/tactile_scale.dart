import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Instant pointer-down tactile scale + Material ripple feedback.
class TactileScale extends StatefulWidget {
  const TactileScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.965,
    this.enableHaptic = false,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool enableHaptic;
  final BorderRadius borderRadius;

  @override
  State<TactileScale> createState() => _TactileScaleState();
}

class _TactileScaleState extends State<TactileScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;

    return AnimatedScale(
      scale: _pressed ? widget.pressedScale : 1.0,
      duration: Duration(milliseconds: _pressed ? 85 : 220),
      curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: Stack(
          alignment: Alignment.center,
          children: [
            widget.child,
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: widget.borderRadius,
                  splashFactory: InkRipple.splashFactory,
                  onTapDown: (_) => _setPressed(true),
                  onTapUp: (_) => _setPressed(false),
                  onTapCancel: () => _setPressed(false),
                  onTap: () {
                    if (widget.enableHaptic) {
                      HapticFeedback.selectionClick();
                    }
                    widget.onTap?.call();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
