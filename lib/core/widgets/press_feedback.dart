import 'package:flutter/material.dart';

/// Reusable tactile press feedback for tappable cards and controls.
class PressFeedback extends StatefulWidget {
  const PressFeedback({super.key, required this.child, this.radius = 16, this.enabled = true});
  final Widget child;
  final double radius;
  final bool enabled;
  @override
  State<PressFeedback> createState() => _PressFeedbackState();
}

class _PressFeedbackState extends State<PressFeedback> {
  bool _pressed = false;
  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }
  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: reduce ? 1 : (_pressed ? .935 : 1),
        duration: Duration(milliseconds: _pressed ? 75 : 360),
        curve: _pressed ? Curves.easeOutBack : Curves.elasticOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            boxShadow: [BoxShadow(
              color: const Color(0xFF12396D).withOpacity(_pressed ? .07 : .16),
              blurRadius: _pressed ? 5 : 14,
              offset: Offset(0, _pressed ? 1 : 4),
            )],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
