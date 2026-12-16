import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

// "Showroom after hours": encre bleu nuit, produits posés sur un socle éclairé,
// prix couleur laiton comme une étiquette, corail pour la remise.
abstract final class Palette {
  static const ink = Color(0xFF0F1724); // fond
  static const deck = Color(0xFF172131); // cartes, listes
  static const raised = Color(0xFF212C3E); // pastilles, champs
  static const text = Color(0xFFECEFF4);
  static const muted = Color(0xFF93A0B4); // texte secondaire (contraste 6,9:1 sur ink)
  static const brass = Color(0xFFF0B541); // prix, action principale
  static const coral = Color(0xFFFF6B5E); // remise, pastille, suppression
  static const mint = Color(0xFF3DD68C); // en stock

  // socle : halo clair au centre, qui se fond vers le bord de la carte
  static const spotlight = RadialGradient(
    center: Alignment(0, -0.15),
    radius: 0.8,
    colors: [Color(0xFF34435C), Color(0xFF1A2434)],
  );
}

// Bricolage Grotesque (police variable) : titres et prix.
// Axe opsz suivi de la taille, interlettrage resserré pour les grands corps.
TextStyle display(double size, {double weight = 700, Color? color}) => TextStyle(
      fontFamily: 'Bricolage',
      fontSize: size,
      fontWeight: weight >= 600 ? FontWeight.w700 : FontWeight.w500,
      fontVariations: [
        FontVariation('wght', weight),
        FontVariation('opsz', size.clamp(12, 96).toDouble()),
      ],
      letterSpacing: size >= 24 ? -0.02 * size : -0.1,
      height: size >= 24 ? 1.1 : 1.25,
      color: color,
    );

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.brass,
    brightness: Brightness.dark,
  ).copyWith(
    primary: Palette.brass,
    onPrimary: Palette.ink,
    secondary: Palette.coral,
    error: Palette.coral,
    surface: Palette.deck,
    surfaceContainerHighest: Palette.raised,
    onSurface: Palette.text,
    onSurfaceVariant: Palette.muted,
  );
  return ThemeData(
    colorScheme: scheme,
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: Palette.ink,
    splashFactory: NoSplash.splashFactory, // pas d'onde Material : retour par échelle
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: Brightness.dark,
      primaryColor: Palette.brass,
      scaffoldBackgroundColor: Palette.ink,
      barBackgroundColor: Palette.ink.withValues(alpha: 0.8),
      textTheme: CupertinoTextThemeData(
        primaryColor: Palette.brass,
        textStyle: const TextStyle(color: Palette.text, fontSize: 17, letterSpacing: -0.2),
        navTitleTextStyle: display(17, weight: 650, color: Palette.text),
        navLargeTitleTextStyle: display(34, weight: 760, color: Palette.text),
      ),
    ),
  );
}

// Section groupée iOS aux couleurs de l'app (les couleurs Cupertino par défaut
// sont des gris neutres qui jurent avec le fond encre).
Widget deckSection({Widget? header, Widget? footer, required List<Widget> children}) {
  return CupertinoListSection.insetGrouped(
    header: header,
    footer: footer,
    backgroundColor: Colors.transparent,
    separatorColor: Colors.white.withValues(alpha: 0.07),
    decoration: BoxDecoration(
      color: Palette.deck,
      borderRadius: BorderRadius.circular(14),
    ),
    children: children,
  );
}
