import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

import '../data/shop_state.dart';
import '../screens/main_shell.dart';

// Icône panier avec pastille : le nombre "pop" à chaque ajout.
// Utilisée dans la barre d'onglets et dans la barre de la page détail.
class CartIcon extends StatefulWidget {
  final bool filled;

  const CartIcon({super.key, this.filled = false});

  @override
  State<CartIcon> createState() => _CartIconState();
}

class _CartIconState extends State<CartIcon> {
  int _lastCount = cartCount;

  @override
  Widget build(BuildContext context) {
    final filled = widget.filled;
    final scheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ValueListenableBuilder<Map<int, int>>(
      valueListenable: cart,
      builder: (context, _, _) {
        final count = cartCount;
        // rebond seulement pour un ajout ; une baisse change le chiffre sans rebond
        final grew = count > _lastCount;
        _lastCount = count;
        return Semantics(
          label: count == 0 ? 'Panier' : 'Panier, $count articles',
          excludeSemantics: true,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(filled ? CupertinoIcons.cart_fill : CupertinoIcons.cart),
              Positioned(
                top: -6,
                right: -10,
                child: AnimatedScale(
                  // jamais depuis 0 : la pastille apparaît depuis 0.5 + opacité
                  scale: count == 0 ? 0.5 : 1,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  child: AnimatedOpacity(
                    opacity: count == 0 ? 0 : 1,
                    duration: const Duration(milliseconds: 150),
                    child: AnimatedSwitcher(
                      duration: Duration(milliseconds: reduceMotion ? 0 : 250),
                      switchInCurve: grew ? Curves.easeOutBack : Curves.easeOut,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.6, end: 1.0).animate(anim),
                          child: child,
                        ),
                      ),
                      child: Container(
                        key: ValueKey(count),
                        constraints: const BoxConstraints(minWidth: 18),
                        height: 18,
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Palette.coral,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: scheme.surface, width: 1.5),
                        ),
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Bouton panier de la page détail : ferme la page et ouvre l'onglet Panier.
class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: const EdgeInsets.only(left: 8, right: 10),
      onPressed: () => showCartTab(context),
      child: const CartIcon(),
    );
  }
}
