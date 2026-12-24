import 'dart:math';

import 'seeded_random.dart';

/// Something handed to the player: coins, hints or both.
class Prize {
  const Prize({this.coins = 0, this.hints = 0});

  final int coins;
  final int hints;

  bool get isEmpty => coins == 0 && hints == 0;

  Prize operator *(int times) =>
      Prize(coins: coins * times, hints: hints * times);

  @override
  bool operator ==(Object other) =>
      other is Prize && other.coins == coins && other.hints == hints;

  @override
  int get hashCode => Object.hash(coins, hints);

  @override
  String toString() => 'Prize($coins coins, $hints hints)';
}

/// What one finished board adds to the day's missions.
class PlayResult {
  const PlayResult({
    required this.stars,
    required this.pieces,
    required this.bestStreak,
    required this.hints,
    this.is3d = false,
    this.isDaily = false,
  });

  final int stars;

  /// Arrows or blocks cleared.
  final int pieces;

  /// The longest run of clears without a miss or a long pause.
  final int bestStreak;
  final int hints;
  final bool is3d;
  final bool isDaily;
}

enum MissionKind { wins, pieces, streak, perfect, noHints, blocks3d, daily }

class Mission {
  const Mission(this.kind, this.goal, this.coins);

  final MissionKind kind;
  final int goal;
  final int coins;

  /// Where a counter that stood at [before] stands after [play].
  int advance(int before, PlayResult play) => min(goal, switch (kind) {
        MissionKind.wins => before + 1,
        MissionKind.pieces => before + play.pieces,
        MissionKind.streak => max(before, play.bestStreak),
        MissionKind.perfect => before + (play.stars >= 3 ? 1 : 0),
        MissionKind.noHints => before + (play.hints == 0 ? 1 : 0),
        MissionKind.blocks3d => before + (play.is3d ? 1 : 0),
        MissionKind.daily => before + (play.isDaily ? 1 : 0),
      });
}

/// Every number behind coins, gifts and missions. Nothing here is random at the
/// moment it is paid out, and nothing that costs money pays out by chance.
class Rewards {
  Rewards._();

  /// Coins for a board, by how much better it went than ever before. Clearing
  /// it a second time for the same stars pays nothing, or the first board of
  /// the game would be a coin machine.
  static int forLevel({
    required int stars,
    required int before,
    bool boss = false,
  }) {
    if (before == 0) return 5 + 5 * stars + (boss ? 20 : 0);
    return 5 * max(0, stars - before);
  }

  /// The daily board pays more, and more still the longer the streak.
  static int forDaily({required int stars, required int streak}) =>
      40 + 10 * stars + 5 * min(streak, 10);

  /// Watching an ad after a win turns its coins into this many times as much.
  static const winMultiplier = 3;

  /// The seven gifts in a row, one a day. A day missed does not send anyone
  /// back to the first: the next gift simply waits.
  static const gifts = [
    Prize(coins: 30),
    Prize(coins: 40),
    Prize(hints: 1),
    Prize(coins: 60),
    Prize(coins: 80),
    Prize(hints: 2),
    Prize(coins: 200, hints: 3),
  ];

  static const starsPerChest = 30;
  static const chest = Prize(coins: 100, hints: 1);

  /// For finishing all three missions of a day.
  static const allMissions = Prize(coins: 50, hints: 1);

  static const hintPrice = 80;
  static const streakPrice = 200;

  /// Coins for watching an ad from the shop, and how often a day.
  static const adCoins = 40;
  static const adCoinsPerDay = 5;

  /// Three missions for the day written as [dateKey]: one that comes from just
  /// playing, one that asks for playing well, and one that points at the daily
  /// board or the 3D mode.
  static List<Mission> missionsFor(String dateKey) {
    final day = int.parse(dateKey.replaceAll('-', ''));
    final rng = SeededRandom(day);
    const steady = [
      Mission(MissionKind.wins, 3, 25),
      Mission(MissionKind.pieces, 80, 25),
      Mission(MissionKind.wins, 5, 40),
      Mission(MissionKind.pieces, 150, 40),
    ];
    const skilful = [
      Mission(MissionKind.streak, 8, 30),
      Mission(MissionKind.perfect, 2, 35),
      Mission(MissionKind.noHints, 3, 35),
      Mission(MissionKind.perfect, 3, 45),
      Mission(MissionKind.streak, 12, 40),
    ];
    const elsewhere = [
      Mission(MissionKind.daily, 1, 30),
      Mission(MissionKind.blocks3d, 1, 25),
      Mission(MissionKind.blocks3d, 2, 40),
    ];
    return [
      steady[rng.nextInt(steady.length)],
      skilful[rng.nextInt(skilful.length)],
      elsewhere[rng.nextInt(elsewhere.length)],
    ];
  }
}

/// A calendar day as it is saved: 2026-12-24.
String dayKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// [days] calendar days before [d]. Counted on the calendar and not in hours:
/// a day on which the clocks change is not 24 of them.
DateTime daysBefore(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day - days);
