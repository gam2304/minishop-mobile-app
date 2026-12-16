import 'package:flutter/material.dart';

import '../data/products_data.dart';
import '../models/product.dart';
import '../theme.dart';
import 'liquid_glass.dart';

// Fin de la promo de la semaine (dimanche soir)
String promoEndLabel(DateTime now) => switch (now.weekday) {
  DateTime.sunday => 'Dernier jour',
  DateTime.saturday => "Jusqu'à demain",
  _ => "Jusqu'à dimanche",
};

// Vitrine : trois vrais produits sur le socle éclairé, et un panneau Liquid Glass
// qui en recouvre une partie, pour que le verre montre ce qu'il floute.
class PromoBanner extends StatelessWidget {
  const PromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final percent = (Product.discountRate * 100).round();
    final ends = promoEndLabel(DateTime.now());
    final shots = [
      for (final p in products)
        if (p.thumbnail != null) p.thumbnail!,
    ].take(3).toList();
    // en fractions du bandeau (décalage depuis la droite, hauteur, largeur/hauteur),
    // dans l'ordre d'empilement : le 2e produit derrière le verre, le 1er devant, au centre
    const placement = {
      1: (0.30, 0.78, 1.0),
      2: (-0.08, 0.62, 1.0),
      0: (0.10, 1.06, 1.0), // photos carrées avec marge : un peu plus haut que le bandeau
    };

    return Semantics(
      container: true,
      excludeSemantics: true,
      label:
          'Promotion : moins $percent % sur tout le catalogue, ${ends.toLowerCase()}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            borderRadius: BorderRadius.circular(22),
            // spot décalé à droite, là où sont posés les produits
            gradient: const RadialGradient(
              center: Alignment(0.6, -0.3),
              radius: 1.1,
              colors: [Color(0xFF34435C), Palette.deck],
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 148),
            child: Stack(
              children: [
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, box) => Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        for (final MapEntry(
                              key: i,
                              value: (right, height, ratio),
                            )
                            in placement.entries)
                          if (i < shots.length)
                            Positioned(
                              right: right * box.maxWidth,
                              bottom: -0.04 * box.maxHeight, // posés sur le bord, légèrement coupés
                              height: height * box.maxHeight,
                              width: height * box.maxHeight * ratio,
                              child: Image.network(
                                shots[i],
                                fit: BoxFit.contain,
                                alignment: Alignment.bottomCenter,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: FractionallySizedBox(
                    widthFactor: 0.58,
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 124),
                      child: LiquidGlass(
                        radius: 16,
                        shadow: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '-$percent % cette semaine',
                                style: display(
                                  21,
                                  weight: 720,
                                  color: Palette.text,
                                ),
                              ),
                              const SizedBox(height: 4),
                              // texte sur verre : plus clair et un peu plus gras (vibrancy)
                              Text(
                                'Sur tout le catalogue, déjà déduit des prix.',
                                style: TextStyle(
                                  color: Palette.text.withValues(alpha: 0.85),
                                  fontSize: 13,
                                  height: 1.3,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Palette.brass.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(100),
                                  border: Border.all(
                                    color: Palette.brass.withValues(
                                      alpha: 0.45,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  ends,
                                  style: const TextStyle(
                                    color: Palette.brass,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
