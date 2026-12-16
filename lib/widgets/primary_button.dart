import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'liquid_glass.dart';
import 'pressable.dart';

// Grand bouton plein largeur (ajout au panier, commande).
class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap; // null : le bouton est grisé
  final bool busy; // envoi en cours : roue d'activité à la place de l'icône

  const PrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    this.onTap,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onTap != null;
    final fg = enabled ? scheme.onPrimary : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Pressable(
        onTap: onTap,
        // verre "prominent" : teinte laiton, reflet en haut, liseré lumineux
        child: CustomPaint(
          foregroundPainter: const GlassRimPainter(radius: 27),
          child: Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: enabled
                  ? scheme.primary
                  : scheme.onSurface.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(27),
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(27),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.55],
                colors: [
                  Colors.white.withValues(alpha: enabled ? 0.28 : 0.06),
                  Colors.white.withValues(alpha: 0),
                ],
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                busy
                    ? CupertinoActivityIndicator(color: fg, radius: 9)
                    : Icon(icon, color: fg, size: 20),
                const SizedBox(width: 8),
                // Flexible : texte agrandi (Dynamic Type) tronqué au lieu de déborder
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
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

// Message flottant arrondi ; un seul à la fois, les taps rapides ne s'empilent pas.
void showToast(
  BuildContext context,
  String text, {
  IconData icon = CupertinoIcons.checkmark_circle_fill,
  SnackBarAction? action,
}) {
  final scheme = Theme.of(context).colorScheme;
  final messenger = ScaffoldMessenger.of(context);
  messenger.removeCurrentSnackBar(); // remplace tout de suite, sans attendre la sortie
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: Duration(seconds: action == null ? 2 : 4),
      elevation: 0,
      backgroundColor: scheme.onSurface.withValues(alpha: 0.92),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      action: action,
      content: Row(
        children: [
          Icon(icon, color: scheme.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: scheme.surface,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
