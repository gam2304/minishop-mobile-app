import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

// Rétrécit dès que le doigt touche (événement brut, sans le délai ~100 ms
// du détecteur de tap dans une liste qui défile).
// Ressort sans rebond qui repart de la valeur et de la vitesse courantes : interruptible.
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

// amortissement 1 (pas de rebond) ; réponse 0,1 s à l'appui, 0,3 s au relâchement
SpringDescription _spring(double response) => SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: math.pow(2 * math.pi / response, 2).toDouble(),
      ratio: 1,
    );
final _pressSpring = _spring(0.1);
final _releaseSpring = _spring(0.3);

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  late final _scale = AnimationController.unbounded(vsync: this, value: 1);
  bool _down = false;
  int? _pointer;
  Offset _origin = Offset.zero;

  void _set(bool down) {
    if (!mounted || _down == down) return;
    _down = down;
    final target = down ? widget.pressedScale : 1.0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scale.value = 1;
      return;
    }
    _scale.animateWith(SpringSimulation(
      down ? _pressSpring : _releaseSpring,
      _scale.value,
      target,
      _scale.velocity,
    ));
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  void _release() {
    if (_pointer != null) _claimedPointers.remove(_pointer);
    _pointer = null;
    _set(false);
  }

  @override
  Widget build(BuildContext context) {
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
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    );
  }
}
