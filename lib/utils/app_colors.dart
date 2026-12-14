import 'package:flutter/material.dart';

class AppColors {
  static const obsidian = Color(0xFF0D0A0B);
  static const charcoal = Color(0xFF171214);
  static const deepBurgundy = Color(0xFF211719);
  static const crimson = Color(0xFFD83B32);
  static const coral = Color(0xFFF27A69);
  static const mutedRose = Color(0xFFA94B4D);
  static const platinum = Color(0xFFD8CECA);
  static const softGray = Color(0xFF988D8D);
  static const primaryText = Color(0xFFF4E8E5);
  static const secondaryText = Color(0xFFB9AAA7);
  static const darkOutline = Color(0xFF49383B);

  static const lightIvory = Color(0xFFF7F1EF);
  static const lightSurface = Color(0xFFFFFCFB);
  static const lightBurgundy = Color(0xFF542B30);
  static const lightCrimson = Color(0xFFB9342D);
  static const lightCoral = Color(0xFFB95C54);
  static const lightText = Color(0xFF2B2021);
  static const lightSecondaryText = Color(0xFF6D5B5B);
  static const lightOutline = Color(0xFFE4D5D2);

  static Color backgroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? obsidian : lightIvory;

  static Color surfaceFor(Brightness brightness) =>
      brightness == Brightness.dark ? charcoal : lightSurface;

  static Color cardFor(Brightness brightness) =>
      brightness == Brightness.dark ? deepBurgundy : lightSurface;

  static Color textFor(Brightness brightness) =>
      brightness == Brightness.dark ? primaryText : lightText;

  static Color secondaryTextFor(Brightness brightness) =>
      brightness == Brightness.dark ? secondaryText : lightSecondaryText;

  static Color accentFor(Brightness brightness) =>
      brightness == Brightness.dark ? crimson : lightCrimson;
}
