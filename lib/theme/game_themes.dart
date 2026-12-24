import 'package:flutter/material.dart';

class GameTheme {
  const GameTheme({
    required this.id,
    required this.name,
    required this.premium,
    this.price = 0,
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
    required this.surface,
    required this.surfaceHigh,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.danger,
    required this.gridLine,
    required this.arrowPalette,
    required this.blockTones,
    this.line,
    this.lineAccent,
  });

  final String id;
  final String name;
  final bool premium;

  /// What it costs in coins, for the themes that are earned by playing.
  final int price;
  final Color bgTop;
  final Color bgMid;
  final Color bgBottom;
  final Color surface;
  final Color surfaceHigh;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color accentSoft;
  final Color success;
  final Color danger;
  final Color gridLine;
  final List<Color> arrowPalette;

  /// Signature stroke colour for the board's neon line art.
  final Color? line;

  /// Second stroke colour, carried by roughly one arrow in seven. Pure
  /// decoration — it breaks up a dense board the way the reference art does.
  final Color? lineAccent;

  /// Which three of [arrowPalette] colour the blocks of the 3D mode, one per
  /// axis they slide along. Chosen to stay apart from each other when a face
  /// is in shadow, and from [accent], which is what a hint lights up in.
  final (int, int, int) blockTones;

  /// Colour of a 3D block that slides along [axis]: 0 sideways, 1 up and
  /// down, 2 front to back.
  Color blockColor(int axis) => arrowPalette[switch (axis) {
        0 => blockTones.$1,
        1 => blockTones.$2,
        _ => blockTones.$3,
      }];

  Color get arrowLine => line ?? arrowPalette.first;
  Color get arrowAccent => lineAccent ?? Colors.white;
}

/// Every palette sits on pure black so the strokes read as lit neon rather
/// than ink on paper. Each theme owns one signature line colour, with an
/// [GameTheme.accent] far enough away in hue that a pulsing hint is obvious
/// against the rest of the board.
class GameThemes {
  static const ocean = GameTheme(
    id: 'ocean',
    name: 'Ocean',
    premium: false,
    bgTop: Color(0xFF000000),
    bgMid: Color(0xFF03090B),
    bgBottom: Color(0xFF000000),
    surface: Color(0xFF0C181C),
    surfaceHigh: Color(0xFF162B31),
    ink: Color(0xFFE8F4F2),
    muted: Color(0xFF7FA5AA),
    accent: Color(0xFFFF6B4A),
    accentSoft: Color(0xFFFF8F75),
    success: Color(0xFF3DDC97),
    danger: Color(0xFFFF5C7A),
    gridLine: Color(0xFF17333A),
    arrowPalette: [
      Color(0xFF5CE1E6),
      Color(0xFFFFB347),
      Color(0xFF7CFFB2),
      Color(0xFFFF7EB6),
      Color(0xFFA78BFA),
      Color(0xFFFFE66D),
    ],
    blockTones: (0, 1, 3),
    line: Color(0xFF5CE1E6),
    lineAccent: Color(0xFFFFFFFF),
  );

  static const midnight = GameTheme(
    id: 'midnight',
    name: 'Midnight',
    premium: false,
    bgTop: Color(0xFF000000),
    bgMid: Color(0xFF060509),
    bgBottom: Color(0xFF000000),
    surface: Color(0xFF15121B),
    surfaceHigh: Color(0xFF231D2D),
    ink: Color(0xFFF3EFFF),
    muted: Color(0xFF968FAB),
    accent: Color(0xFF5B8CFF),
    accentSoft: Color(0xFF8AAEFF),
    success: Color(0xFF5EEAD4),
    danger: Color(0xFFFF4D6D),
    gridLine: Color(0xFF2A2435),
    arrowPalette: [
      Color(0xFFF98A9C),
      Color(0xFFC4B5FD),
      Color(0xFF86EFAC),
      Color(0xFFFDA4AF),
      Color(0xFFFDE68A),
      Color(0xFF67E8F9),
    ],
    blockTones: (0, 1, 4),
    line: Color(0xFFF98A9C),
    lineAccent: Color(0xFFFFFFFF),
  );

  static const ember = GameTheme(
    id: 'ember',
    name: 'Ember',
    premium: false,
    bgTop: Color(0xFF000000),
    bgMid: Color(0xFF0A0503),
    bgBottom: Color(0xFF000000),
    surface: Color(0xFF1B100C),
    surfaceHigh: Color(0xFF2C1C15),
    ink: Color(0xFFFFF1E8),
    muted: Color(0xFFB4917F),
    accent: Color(0xFFFFD166),
    accentSoft: Color(0xFFFFE19B),
    success: Color(0xFFB8E986),
    danger: Color(0xFFFF4D4D),
    gridLine: Color(0xFF3A241C),
    arrowPalette: [
      Color(0xFFFF8A4C),
      Color(0xFFFFB347),
      Color(0xFFFFD166),
      Color(0xFFFF8FAB),
      Color(0xFF90E0A8),
      Color(0xFFFFC9A3),
    ],
    blockTones: (0, 3, 4),
    line: Color(0xFFFF8A4C),
    lineAccent: Color(0xFFFFFFFF),
  );

  static const aurora = GameTheme(
    id: 'aurora',
    name: 'Aurora',
    premium: true,
    bgTop: Color(0xFF000000),
    bgMid: Color(0xFF04080A),
    bgBottom: Color(0xFF000000),
    surface: Color(0xFF101720),
    surfaceHigh: Color(0xFF1B2533),
    ink: Color(0xFFE7FFF8),
    muted: Color(0xFF86B4AC),
    accent: Color(0xFF2EE6A6),
    accentSoft: Color(0xFF7CF5C8),
    success: Color(0xFF5CE1E6),
    danger: Color(0xFFFF4D8D),
    gridLine: Color(0xFF26304A),
    arrowPalette: [
      Color(0xFF9D7BFF),
      Color(0xFF2EE6A6),
      Color(0xFFB8F2E6),
      Color(0xFFFFB4A2),
      Color(0xFFA5B4FC),
      Color(0xFFFDE68A),
    ],
    blockTones: (0, 3, 5),
    line: Color(0xFF9D7BFF),
    lineAccent: Color(0xFFFFFFFF),
  );

  static const noir = GameTheme(
    id: 'noir',
    name: 'Noir',
    premium: true,
    bgTop: Color(0xFF000000),
    bgMid: Color(0xFF050505),
    bgBottom: Color(0xFF000000),
    surface: Color(0xFF151515),
    surfaceHigh: Color(0xFF242424),
    ink: Color(0xFFF5F5F5),
    muted: Color(0xFF9A9A9A),
    accent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFD9D9D9),
    success: Color(0xFFB0B0B0),
    danger: Color(0xFFFF4D4D),
    gridLine: Color(0xFF2E2E2E),
    arrowPalette: [
      Color(0xFFBDBDBD),
      Color(0xFFD4D4D4),
      Color(0xFFA3A3A3),
      Color(0xFFFF8A80),
      Color(0xFF80CBC4),
      Color(0xFFFFE082),
    ],
    blockTones: (1, 4, 5),
    line: Color(0xFFBDBDBD),
    lineAccent: Color(0xFFFFFFFF),
  );

  static const solar = GameTheme(
    id: 'solar',
    name: 'Solar',
    premium: true,
    bgTop: Color(0xFF000000),
    bgMid: Color(0xFF0A0803),
    bgBottom: Color(0xFF000000),
    surface: Color(0xFF1A1509),
    surfaceHigh: Color(0xFF2A2212),
    ink: Color(0xFFFFF8E7),
    muted: Color(0xFFB8A782),
    accent: Color(0xFFFF6E40),
    accentSoft: Color(0xFFFF9A76),
    success: Color(0xFFAED581),
    danger: Color(0xFFFF5252),
    gridLine: Color(0xFF3A3018),
    arrowPalette: [
      Color(0xFFFFC107),
      Color(0xFFFF9800),
      Color(0xFFFFECB3),
      Color(0xFFFFAB91),
      Color(0xFF80CBC4),
      Color(0xFFFFF59D),
    ],
    blockTones: (0, 3, 4),
    line: Color(0xFFFFC107),
    lineAccent: Color(0xFFFFFFFF),
  );

  // Bought with coins, cheapest first: a week or so of play each.
  static const jungle = GameTheme(
    id: 'jungle',
    name: 'Jungle',
    premium: false,
    price: 1200,
    bgTop: Color(0xFF000000),
    bgMid: Color(0xFF030A05),
    bgBottom: Color(0xFF000000),
    surface: Color(0xFF0C1A10),
    surfaceHigh: Color(0xFF17301D),
    ink: Color(0xFFEEFBEF),
    muted: Color(0xFF86AB8D),
    accent: Color(0xFFFF6BD0),
    accentSoft: Color(0xFFFF9BE0),
    success: Color(0xFF7CF08A),
    danger: Color(0xFFFF5470),
    gridLine: Color(0xFF1B3822),
    arrowPalette: [
      Color(0xFF6BF178),
      Color(0xFFFFD166),
      Color(0xFF5CD6FF),
      Color(0xFFB8F26B),
      Color(0xFFFF9F6B),
      Color(0xFFC9A7FF),
    ],
    blockTones: (0, 1, 2),
    line: Color(0xFF6BF178),
    lineAccent: Color(0xFFFFFFFF),
  );

  static const electric = GameTheme(
    id: 'electric',
    name: 'Electric',
    premium: false,
    price: 2000,
    bgTop: Color(0xFF000000),
    bgMid: Color(0xFF03060D),
    bgBottom: Color(0xFF000000),
    surface: Color(0xFF0C1424),
    surfaceHigh: Color(0xFF182644),
    ink: Color(0xFFEAF1FF),
    muted: Color(0xFF8398BE),
    accent: Color(0xFFFFD93D),
    accentSoft: Color(0xFFFFE680),
    success: Color(0xFF4DE8B0),
    danger: Color(0xFFFF5277),
    gridLine: Color(0xFF1C2E52),
    arrowPalette: [
      Color(0xFF4D9DFF),
      Color(0xFFFF7AC6),
      Color(0xFF6BF0D8),
      Color(0xFF8FB8FF),
      Color(0xFFFF9A5C),
      Color(0xFFB79CFF),
    ],
    blockTones: (0, 1, 2),
    line: Color(0xFF4D9DFF),
    lineAccent: Color(0xFFFFFFFF),
  );

  static const candy = GameTheme(
    id: 'candy',
    name: 'Candy',
    premium: false,
    price: 3000,
    bgTop: Color(0xFF000000),
    bgMid: Color(0xFF0B040A),
    bgBottom: Color(0xFF000000),
    surface: Color(0xFF1E0E1C),
    surfaceHigh: Color(0xFF351A32),
    ink: Color(0xFFFFF0FB),
    muted: Color(0xFFBA8FB2),
    accent: Color(0xFF3DF2C4),
    accentSoft: Color(0xFF85F8DC),
    success: Color(0xFF8CF29A),
    danger: Color(0xFFFF4F5E),
    gridLine: Color(0xFF3D1F39),
    arrowPalette: [
      Color(0xFFFF6BDB),
      Color(0xFFFFC24D),
      Color(0xFF8C9BFF),
      Color(0xFFFF9FE8),
      Color(0xFFFFF07A),
      Color(0xFFC58CFF),
    ],
    blockTones: (0, 1, 2),
    line: Color(0xFFFF6BDB),
    lineAccent: Color(0xFFFFFFFF),
  );

  static const arctic = GameTheme(
    id: 'arctic',
    name: 'Arctic',
    premium: false,
    price: 4500,
    bgTop: Color(0xFF000000),
    bgMid: Color(0xFF04080B),
    bgBottom: Color(0xFF000000),
    surface: Color(0xFF101A21),
    surfaceHigh: Color(0xFF1E2F3A),
    ink: Color(0xFFF2FAFF),
    muted: Color(0xFF93AAB8),
    accent: Color(0xFFFF7F50),
    accentSoft: Color(0xFFFFA683),
    success: Color(0xFF67E8B5),
    danger: Color(0xFFFF4D6D),
    gridLine: Color(0xFF243844),
    arrowPalette: [
      Color(0xFFBFEAFF),
      Color(0xFF6FA8FF),
      Color(0xFFF7B8D8),
      Color(0xFFDDF4FF),
      Color(0xFF8FF0E0),
      Color(0xFFC7C4FF),
    ],
    blockTones: (0, 1, 2),
    line: Color(0xFFBFEAFF),
    lineAccent: Color(0xFFFFFFFF),
  );

  static const all = [
    ocean,
    midnight,
    ember,
    jungle,
    electric,
    candy,
    arctic,
    aurora,
    noir,
    solar,
  ];

  static GameTheme byId(String id) =>
      all.firstWhere((t) => t.id == id, orElse: () => ocean);
}
