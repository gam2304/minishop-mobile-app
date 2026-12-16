import 'dart:ui';

import 'package:flutter/material.dart';

import 'pressable.dart';

// Matière "Liquid Glass" partagée (barre d'onglets, bannière, boutons flottants) :
// flou + saturation du contenu derrière, teinte encre, reflet en haut, liseré lumineux.
// Contraste renforcé : verre presque opaque (pas d'API "réduire la transparence" en Flutter).
class LiquidGlass extends StatelessWidget {
  final Widget child;
  final double radius;
  final double? height;
  final bool shadow;

  const LiquidGlass({
    super.key,
    required this.child,
    required this.radius,
    this.height,
    this.shadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final solid = MediaQuery.highContrastOf(context);
    final shape = BorderRadius.circular(radius);
    Widget glass = ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        // flou puis saturation : les couleurs du contenu "vibrent" à travers le verre
        filter: ImageFilter.compose(
          outer: const ColorFilter.matrix(_saturate),
          inner: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        ),
        child: CustomPaint(
          foregroundPainter: GlassRimPainter(radius: radius),
          // teinte puis reflet : deux couches, une BoxDecoration ignore color si gradient est donné
          child: ColoredBox(
            color: const Color(0xFF1A2434)
                .withValues(alpha: solid ? 0.97 : 0.55),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                // reflet : la lumière accroche le haut de la matière
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.6],
                  colors: [
                    Colors.white.withValues(alpha: 0.08),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
    if (!shadow) return glass;
    // ombre douce : la matière flotte au-dessus du contenu
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: glass,
    );
  }
}

// matrice de saturation x1.8 (luminance Rec. 709)
const _saturate = <double>[
  0.2126 * -0.8 + 1.8,
  0.7152 * -0.8,
  0.0722 * -0.8,
  0,
  0,
  0.2126 * -0.8,
  0.7152 * -0.8 + 1.8,
  0.0722 * -0.8,
  0,
  0,
  0.2126 * -0.8,
  0.7152 * -0.8,
  0.0722 * -0.8 + 1.8,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
];

// Liseré : plus lumineux en haut à gauche et en bas à droite, comme un bord de verre
class GlassRimPainter extends CustomPainter {
  final double radius;

  const GlassRimPainter({required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0, 0.5, 1],
        colors: [
          Colors.white.withValues(alpha: 0.35),
          Colors.white.withValues(alpha: 0.05),
          Colors.white.withValues(alpha: 0.2),
        ],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(radius)),
      paint,
    );
  }

  @override
  bool shouldRepaint(GlassRimPainter old) => old.radius != radius;
}

// Bouton rond en verre (44 pt, cible tactile Apple), flottant au-dessus du contenu.
class GlassIconButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final String? label;

  const GlassIconButton({
    super.key,
    required this.child,
    this.onTap,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final glass = LiquidGlass(
      radius: 22,
      child: SizedBox.square(dimension: 44, child: Center(child: child)),
    );
    // sans onTap, l'enfant gère lui-même l'appui (ex. FavoriteButton)
    if (onTap == null) return glass;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: label != null,
      child: Pressable(pressedScale: 0.92, onTap: onTap, child: glass),
    );
  }
}
