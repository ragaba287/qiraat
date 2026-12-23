import 'package:flutter/material.dart';

import 'data.dart';

/// ألوان مستوحاة من المصحف: ورق كريمي، أخضر غامق، وذهبي.
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.paper,
    required this.card,
    required this.ink,
    required this.muted,
    required this.line,
    required this.gold,
    required this.goldInk,
    required this.letter,
    required this.ha,
    required this.mim,
  });

  final Color paper, card, ink, muted, line, gold, goldInk, letter, ha, mim;

  Color diff(DiffType t) => switch (t) {
        DiffType.letter => letter,
        DiffType.haKinaya => ha,
        DiffType.mimSila => mim,
        DiffType.none => ink,
      };

  static const light = Palette(
    paper: Color(0xFFF7F3EA),
    card: Color(0xFFFFFDF8),
    ink: Color(0xFF1F2A24),
    muted: Color(0xFF5E6B63),
    line: Color(0xFFE3DCCB),
    gold: Color(0xFFC9A961),
    goldInk: Color(0xFF8A6A2B),
    letter: Color(0xFFB0127A),
    ha: Color(0xFF1F55C9),
    mim: Color(0xFFD32F2F),
  );

  static const dark = Palette(
    paper: Color(0xFF111714),
    card: Color(0xFF1A221E),
    ink: Color(0xFFE9E3D4),
    muted: Color(0xFF9CA89F),
    line: Color(0xFF2C3731),
    gold: Color(0xFFC9A961),
    goldInk: Color(0xFFE2C27D),
    letter: Color(0xFFF07AC4),
    ha: Color(0xFF8AB4F8),
    mim: Color(0xFFFF8A80),
  );

  static Palette of(BuildContext c) => Theme.of(c).extension<Palette>()!;

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) =>
      (other is Palette && t > .5) ? other : this;
}

const Color brandGreen = Color(0xFF1E5B4A);

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.light ? Palette.light : Palette.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: brandGreen,
    brightness: b,
    primary: b == Brightness.light ? brandGreen : const Color(0xFF7FC3A8),
    surface: p.paper,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.paper,
    fontFamily: 'Plex',
    extensions: [p],
    appBarTheme: AppBarTheme(
      backgroundColor: p.paper,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.card,
      indicatorColor: scheme.primary.withValues(alpha: .14),
    ),
    dividerColor: p.line,
  );
}

TextStyle quranStyle(BuildContext c, double size, {String family = 'Qumbul'}) => TextStyle(
      fontFamily: family,
      fontSize: size,
      height: 2.0,
      color: Palette.of(c).ink,
    );
