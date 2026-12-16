import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import 'liquid_glass.dart';

class GlassTabItem {
  final String label;
  final Widget icon;
  final Widget activeIcon;

  const GlassTabItem({required this.label, required this.icon, required this.activeIcon});
}

// Barre d'onglets flottante façon "Liquid Glass" :
// capsule translucide (flou + saturation), liseré lumineux, reflet en haut,
// et une "lentille" qui glisse vers l'onglet choisi avec un ressort.
// On peut aussi faire glisser le doigt sur la barre pour déplacer la lentille.
class GlassTabBar extends StatefulWidget {
  static const height = 64.0;

  final int index;
  final List<GlassTabItem> items;
  final ValueChanged<int> onSelect;

  const GlassTabBar({super.key, required this.index, required this.items, required this.onSelect});

  @override
  State<GlassTabBar> createState() => _GlassTabBarState();
}

class _GlassTabBarState extends State<GlassTabBar> with SingleTickerProviderStateMixin {
  // position de la lentille, en unités d'onglet (0 = premier onglet)
  late final _pos = AnimationController.unbounded(vsync: this, value: widget.index.toDouble());

  // ressort Apple : amortissement 0.8, réponse ~0.35 s -> raideur (2π / 0.35)²
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: math.pow(2 * math.pi / 0.35, 2).toDouble(),
    ratio: 0.8,
  );

  bool _pressed = false;
  bool _dragging = false;
  double _dragRaw = 0;
  int _hovered = 0;

  int get _last => widget.items.length - 1;

  @override
  void didUpdateWidget(GlassTabBar old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !_dragging) _springTo(widget.index);
  }

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  // repart de la position ET de la vitesse courantes : interruptible, sans à-coup
  void _springTo(int i, [double? velocity]) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pos.value = i.toDouble();
      return;
    }
    _pos.animateWith(SpringSimulation(_spring, _pos.value, i.toDouble(), velocity ?? _pos.velocity));
  }

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  // résistance progressive au-delà des bords (rubber-band), au lieu d'un arrêt sec
  double _rubber(double x) {
    double band(double o) => (o * 0.55) / (1 + 0.55 * o);
    if (x < 0) return -band(-x);
    if (x > _last) return _last + band(x - _last);
    return x;
  }

  int _indexAt(double dx, double itemWidth) => ((dx - 4) / itemWidth).floor().clamp(0, _last);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    const radius = GlassTabBar.height / 2;

    return LayoutBuilder(builder: (context, box) {
      // max(0) : la première image Android peut avoir une largeur nulle
      final itemWidth = math.max(0.0, box.maxWidth - 8) / widget.items.length;

      return Semantics(
        container: true,
        explicitChildNodes: true,
        child: LiquidGlass(
          radius: radius,
          height: GlassTabBar.height,
          child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (_) => _setPressed(true),
                    onTapCancel: () => _setPressed(false),
                    onTapUp: (d) {
                      _setPressed(false);
                      final i = _indexAt(d.localPosition.dx, itemWidth);
                      HapticFeedback.selectionClick();
                      widget.onSelect(i);
                    },
                    onHorizontalDragStart: (d) {
                      _pos.stop();
                      _dragging = true;
                      _dragRaw = _pos.value;
                      _hovered = _pos.value.round();
                      _setPressed(true);
                    },
                    onHorizontalDragUpdate: (d) {
                      // la lentille suit le doigt 1:1
                      _dragRaw += d.delta.dx / itemWidth;
                      _pos.value = _rubber(_dragRaw);
                      final h = _pos.value.round().clamp(0, _last);
                      if (h != _hovered) {
                        _hovered = h;
                        HapticFeedback.selectionClick();
                      }
                    },
                    onHorizontalDragEnd: (d) {
                      _dragging = false;
                      _setPressed(false);
                      // projection de l'élan (formule Apple, décélération 0.99), puis onglet le plus proche
                      final v = d.velocity.pixelsPerSecond.dx / itemWidth;
                      final projected = _pos.value + v / 1000 * 0.99 / (1 - 0.99);
                      final target = projected.round().clamp(0, _last);
                      widget.onSelect(target);
                      _springTo(target, v); // la vitesse du doigt passe au ressort
                    },
                    onHorizontalDragCancel: () {
                      _dragging = false;
                      _setPressed(false);
                      _springTo(widget.index);
                    },
                    child: AnimatedBuilder(
                      animation: _pos,
                      builder: (context, _) => Stack(
                        children: [
                          // la lentille
                          Positioned(
                            left: 4 + _pos.value * itemWidth,
                            top: 4,
                            bottom: 4,
                            width: itemWidth,
                            child: AnimatedScale(
                              // grossit sous le doigt, comme une goutte qui se soulève
                              scale: _pressed && !MediaQuery.disableAnimationsOf(context) ? 1.1 : 1,
                              duration: const Duration(milliseconds: 160),
                              curve: Curves.easeOut,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                decoration: BoxDecoration(
                                  color: scheme.onSurface.withValues(alpha: _pressed ? 0.1 : 0.07),
                                  borderRadius: BorderRadius.circular(radius),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: _pressed ? 0.6 : (dark ? 0.12 : 0.4)),
                                    width: 0.8,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              const SizedBox(width: 4),
                              for (var i = 0; i < widget.items.length; i++)
                                _item(i, itemWidth, scheme),
                              const SizedBox(width: 4),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
      );
    });
  }

  Widget _item(int i, double width, ColorScheme scheme) {
    final item = widget.items[i];
    // la couleur suit la lentille : l'onglet s'allume à mesure qu'elle arrive
    final t = (1 - (_pos.value - i).abs()).clamp(0.0, 1.0);
    final color = Color.lerp(scheme.onSurface.withValues(alpha: 0.85), scheme.primary, t)!;
    return Semantics(
      button: true,
      selected: widget.index == i,
      label: item.label,
      excludeSemantics: true,
      onTap: () => widget.onSelect(i),
      child: SizedBox(
        width: width,
        child: IconTheme(
          data: IconThemeData(color: color, size: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              t > 0.5 ? item.activeIcon : item.icon,
              const SizedBox(height: 3),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                // texte sur verre : un peu plus gras et espacé pour rester lisible
                style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.1),
                textScaler: TextScaler.noScaling, // la capsule a une hauteur fixe
              ),
            ],
          ),
        ),
      ),
    );
  }
}
