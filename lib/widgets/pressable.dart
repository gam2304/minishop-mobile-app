import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

// Rétrécit dès que le doigt touche (événement brut, sans le délai ~100 ms
// du détecteur de tap dans une liste qui défile).
// AnimatedScale repart de la valeur courante, donc l'animation est interruptible.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.97,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

// Pointeurs déjà "pris" par un Pressable intérieur : le plus profond reçoit
// l'appui en premier, ses ancêtres l'ignorent (appuyer sur le cœur ne rétrécit pas la carte).
final _claimedPointers = <int>{};

class _PressableState extends State<Pressable> {
  bool _down = false;
  int? _pointer;
  Offset _origin = Offset.zero;

  void _set(bool down) {
    if (mounted && _down != down) setState(() => _down = down);
  }

  void _release() {
    if (_pointer != null) _claimedPointers.remove(_pointer);
    _pointer = null;
    _set(false);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final enabled = widget.onTap != null;
    return Listener(
      onPointerDown: (e) {
        if (!enabled || !_claimedPointers.add(e.pointer)) return;
        _pointer = e.pointer;
        _origin = e.position;
        _set(true);
      },
      onPointerMove: (e) {
        // le doigt part en défilement : on relâche
        if (e.pointer == _pointer && (e.position - _origin).distance > kTouchSlop) _release();
      },
      onPointerUp: (e) {
        if (e.pointer == _pointer) _release();
      },
      onPointerCancel: (e) {
        if (e.pointer == _pointer) _release();
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down && !reduceMotion ? widget.pressedScale : 1,
          // appui rapide, relâchement un peu plus doux
          duration: Duration(milliseconds: _down ? 100 : 200),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}
