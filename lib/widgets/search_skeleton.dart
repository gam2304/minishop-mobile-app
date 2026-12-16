import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme.dart';

// Squelette de résultats : mêmes dimensions qu'une ProductRow, pour que la liste
// ne saute pas quand les vrais résultats arrivent. Pulsation douce de l'opacité
// (fixe si l'utilisateur réduit les animations).
class SearchSkeleton extends StatefulWidget {
  final int rows;

  const SearchSkeleton({super.key, this.rows = 6});

  @override
  State<SearchSkeleton> createState() => _SearchSkeletonState();
}

class _SearchSkeletonState extends State<SearchSkeleton>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  // 0,45 -> 1 avec un ease-in-out : virage doux à chaque extrémité
  late final _opacity = Tween(begin: 0.45, end: 1.0)
      .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 0.5;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fill = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08);
    Widget bar(double widthFactor, double height) => FractionallySizedBox(
          widthFactor: widthFactor,
          alignment: Alignment.centerLeft,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(height / 2),
            ),
          ),
        );

    return Semantics(
      label: 'Recherche en cours',
      excludeSemantics: true,
      child: FadeTransition(
        opacity: _opacity,
        child: deckSection(
          header: bar(0.35, 12),
          children: [
            for (var i = 0; i < widget.rows; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: BorderRadius.circular(5.6),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // largeurs variées : ressemble à de vrais titres
                          bar(i.isEven ? 0.7 : 0.55, 14),
                          const SizedBox(height: 8),
                          bar(0.3, 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
