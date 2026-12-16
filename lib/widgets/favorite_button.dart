import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../data/shop_state.dart';
import 'pressable.dart';

class FavoriteButton extends StatefulWidget {
  final int productId;

  const FavoriteButton({super.key, required this.productId});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  // échelle pilotée par un ressort ; au repos = 1, rien ne joue à l'affichage
  late final _scale = AnimationController.unbounded(vsync: this, value: 1);

  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 500,
    ratio: 0.55, // petit rebond : mérité, il suit un geste de l'utilisateur
  );

  void _toggle() {
    HapticFeedback.lightImpact(); // même frame que le changement visuel
    toggleFavorite(widget.productId);
    if (MediaQuery.disableAnimationsOf(context)) return;
    // impulsion vers le bas depuis la valeur ET la vitesse courantes : interruptible
    _scale.animateWith(
      SpringSimulation(_spring, _scale.value, 1, _scale.velocity - 9),
    );
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<int>>(
      valueListenable: favorites,
      builder: (context, favs, _) {
        final isFavorite = favs.contains(widget.productId);
        return Semantics(
          button: true,
          toggled: isFavorite,
          label: 'Favori',
          child: Pressable(
            pressedScale: 0.85,
            onTap: _toggle,
            child: SizedBox.square(
              dimension: 44, // cible tactile minimale Apple
              child: ScaleTransition(
                scale: _scale,
                child: Icon(
                  isFavorite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                  size: 22,
                  color: isFavorite
                      ? Palette.coral
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
