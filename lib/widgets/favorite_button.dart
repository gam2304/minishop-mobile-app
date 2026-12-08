import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({super.key});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      toggled: isFavorite,
      label: 'Favori',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact(); // même frame que le changement visuel
          setState(() => isFavorite = !isFavorite);
        },
        child: SizedBox.square(
          dimension: 40,
          // petit rebond : mérité, car il suit un geste de l'utilisateur
          child: TweenAnimationBuilder<double>(
            key: ValueKey(isFavorite),
            tween: Tween(begin: reduceMotion ? 1 : 0.6, end: 1),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
            child: Icon(
              isFavorite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
              size: 22,
              color: isFavorite
                  ? const Color(0xFFFF375F)
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
