import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/progress_store.dart';
import '../logic/endless_levels.dart';
import '../logic/game_controller.dart';
import '../logic/level_generator.dart';
import '../logic/rewards.dart';
import '../models/block_arrow.dart';
import '../models/level.dart';
import '../theme/app_theme.dart';
import '../theme/block_worlds.dart';
import 'coin.dart';
import 'game_board.dart';
import 'reward_panels.dart';
import 'shape_preview.dart';

/// The board to play next, as it will look, over the button that starts it.
class PlayCard extends StatelessWidget {
  const PlayCard({
    super.key,
    required this.id,
    required this.level,
    required this.onPlay,
  });

  final int id;

  /// Null until it has been made; the space for it is kept.
  final LevelData? level;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = AppStore.instance;
    final level = this.level;
    final pack = LevelCatalog.packs.firstWhere(
      (p) => id >= p.startId && id <= p.endId,
    );
    final done = id - pack.startId;
    final size = pack.endId - pack.startId + 1;
    return Pressable(
      onTap: onPlay,
      child: GlowCard(
        tint: AppColors.accent,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.gameLevelNumber(id),
                        style: boldText(12, AppColors.accentSoft, spacing: 1.6),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          pack.name,
                          style: boldText(26, AppColors.ink),
                        ),
                      ),
                      Text(
                        level?.difficulty ?? '',
                        style: TextStyle(color: AppColors.muted, fontSize: 14),
                      ),
                      const SizedBox(height: 14),
                      Bar(value: done / size, color: AppColors.accentSoft),
                      const SizedBox(height: 6),
                      Text(
                        '$done / $size',
                        style: boldText(12, AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                _BoardWindow(level: level),
              ],
            ),
            const SizedBox(height: 16),
            Shine(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onPlay,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        const Icon(Icons.play_arrow_rounded, size: 26),
                        const SizedBox(width: 6),
                        Text(
                          id <= 1 && store.clearedCount == 0
                              ? l.actionStart
                              : l.actionContinue(id),
                          style: const TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoardWindow extends StatefulWidget {
  const _BoardWindow({required this.level});

  final LevelData? level;

  @override
  State<_BoardWindow> createState() => _BoardWindowState();
}

class _BoardWindowState extends State<_BoardWindow> {
  PlaySession? _session;

  @override
  void initState() {
    super.initState();
    _take();
  }

  @override
  void didUpdateWidget(_BoardWindow old) {
    super.didUpdateWidget(old);
    if (old.level != widget.level) _take();
  }

  void _take() {
    final level = widget.level;
    _session = level == null ? null : PlaySession(level.clone());
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return Container(
      width: 132,
      height: 132,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: AppColors.bgTop.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.arrowLine.withValues(alpha: 0.30)),
      ),
      child: AnimatedOpacity(
        opacity: session == null ? 0 : 1,
        duration: const Duration(milliseconds: 320),
        child: session == null
            ? null
            : IgnorePointer(
                child: ExcludeSemantics(
                  child: RepaintBoundary(
                    child: GameBoard(session: session, onTap: (_) {}),
                  ),
                ),
              ),
      ),
    );
  }
}

/// The next 3D level, turning on its table.
class BlocksCard extends StatelessWidget {
  const BlocksCard({
    super.key,
    required this.id,
    required this.level,
    required this.height,
    required this.onPlay,
  });

  final int id;
  final BlockLevel? level;
  final double height;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final world = BlockWorld.of(EndlessLevels.worldOf(id));
    final level = this.level;
    return Pressable(
      label: '${l.nav3d}. ${l.gameLevelNumber(id)}',
      onTap: onPlay,
      child: GlowCard(
        tint: world.glow,
        height: height,
        padding: EdgeInsets.zero,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (level != null)
              Positioned.fill(
                top: 4,
                bottom: 40,
                child: ShapePreview(level: level, world: world),
              ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 11,
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(l.nav3d, style: boldText(17, AppColors.ink)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('$id', style: boldText(17, world.bright)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Today's board and the streak it keeps alive.
class DailyCard extends StatelessWidget {
  const DailyCard({
    super.key,
    required this.height,
    required this.onPlay,
    required this.onSave,
  });

  final double height;
  final VoidCallback onPlay;

  /// Tapped when there is a broken streak to put back together.
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = AppStore.instance;
    final streak = store.dailyStreak;
    final best = store.dailyBestStars;
    final lost = store.lostStreak;
    final lit = streak > 0 || lost > 0;
    final status = lost > 0
        ? l.streakSaveTitle(lost)
        : best == null
            ? l.homeDailyOpen
            : l.homeDailyDone;
    return Pressable(
      label: '${l.navDaily}. ${l.dailyStreakDays(streak)}. $status',
      onTap: lost > 0 ? onSave : onPlay,
      child: GlowCard(
        tint: flame,
        strength: lit ? 1 : 0.55,
        height: height,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 40,
                  color: lit ? flame : AppColors.muted,
                  shadows: [
                    if (lit)
                      Shadow(color: flame.withValues(alpha: 0.6), blurRadius: 16),
                  ],
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${lost > 0 ? lost : streak}',
                      style: boldText(34, AppColors.ink),
                    ),
                  ),
                ),
                if (best != null)
                  Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                    size: 24,
                  ),
              ],
            ),
            const Spacer(),
            const WeekRow(),
            const Spacer(),
            Text(l.navDaily, style: boldText(17, AppColors.ink)),
            const SizedBox(height: 1),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                status,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: lost > 0 ? flame : AppColors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The last seven days, today last: cleared, saved, missed or still open.
class WeekRow extends StatelessWidget {
  const WeekRow({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final played = {for (final r in store.dailyHistory.take(8)) r.date};
    final saved = store.savedDays;
    final letter = DateFormat(
      'EEEEE',
      AppLocalizations.of(context).localeName,
    );
    final now = store.clock();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var back = 6; back >= 0; back--)
          () {
            final day = daysBefore(now, back);
            final key = dayKey(day);
            final done = played.contains(key);
            return Column(
              children: [
                Text(
                  letter.format(day),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: back == 0 ? AppColors.ink : AppColors.muted,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? flame
                        : saved.contains(key)
                            ? flame.withValues(alpha: 0.35)
                            : AppColors.ink.withValues(alpha: 0.10),
                    border: back == 0 && !done
                        ? Border.all(color: flame, width: 1.6)
                        : null,
                  ),
                  child: done
                      ? const Icon(
                          Icons.check_rounded,
                          size: 10,
                          color: Color(0xFF3A1600),
                        )
                      : null,
                ),
              ],
            );
          }(),
      ],
    );
  }
}

/// Today's three missions, with a button on each one that is finished.
class MissionsCard extends StatelessWidget {
  const MissionsCard({super.key, required this.onCollect});

  final void Function(int index) onCollect;

  static String text(AppLocalizations l, Mission m) => switch (m.kind) {
        MissionKind.wins => l.missionWins(m.goal),
        MissionKind.pieces => l.missionPieces(m.goal),
        MissionKind.streak => l.missionStreak(m.goal),
        MissionKind.perfect => l.missionPerfect(m.goal),
        MissionKind.noHints => l.missionNoHints(m.goal),
        MissionKind.blocks3d => l.missionBlocks(m.goal),
        MissionKind.daily => l.missionDaily,
      };

  static IconData icon(MissionKind kind) => switch (kind) {
        MissionKind.wins => Icons.flag_rounded,
        MissionKind.pieces => Icons.north_east_rounded,
        MissionKind.streak => Icons.bolt_rounded,
        MissionKind.perfect => Icons.star_rounded,
        MissionKind.noHints => Icons.psychology_rounded,
        MissionKind.blocks3d => Icons.view_in_ar_rounded,
        MissionKind.daily => Icons.local_fire_department_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final missions = AppStore.instance.missions;
    final all = missions.every((m) => m.claimed);
    return GlowCard(
      tint: AppColors.success,
      strength: 0.45,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.homeMissions, style: boldText(17, AppColors.ink)),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  all ? l.homeMissionsDone : l.homeMissionsBonus,
                  style: TextStyle(color: AppColors.muted, fontSize: 12.5),
                ),
              ),
              if (!all) ...[
                const SizedBox(width: 10),
                const PrizeRow(Rewards.allMissions, size: 16),
              ],
            ],
          ),
          for (final (i, m) in missions.indexed) ...[
            const SizedBox(height: 12),
            _MissionRow(state: m, onCollect: () => onCollect(i)),
          ],
        ],
      ),
    );
  }
}

class _MissionRow extends StatelessWidget {
  const _MissionRow({required this.state, required this.onCollect});

  final MissionState state;
  final VoidCallback onCollect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = state.mission;
    final tint = state.done ? AppColors.success : AppColors.accentSoft;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: tint.withValues(alpha: 0.16),
          ),
          child: Icon(MissionsCard.icon(m.kind), color: tint, size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                MissionsCard.text(l, m),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: state.claimed ? AppColors.muted : AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Bar(value: state.progress / m.goal, color: tint),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${state.progress}/${m.goal}',
                    style: boldText(11, AppColors.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 74,
          child: state.claimed
              ? Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 26,
                )
              : state.ready
                  ? Pressable(
                      label: '${l.collect}. ${l.coinsCount(m.coins)}',
                      onTap: onCollect,
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Gold.main,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Gold.main.withValues(alpha: 0.45),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: PrizeRow(
                            Prize(coins: m.coins),
                            size: 19,
                            color: Gold.ink,
                          ),
                        ),
                      ),
                    )
                  : Center(child: PrizeRow(Prize(coins: m.coins), size: 18)),
        ),
      ],
    );
  }
}

/// The chest that fills with every star won, in either mode.
class ChestCard extends StatelessWidget {
  const ChestCard({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = AppStore.instance;
    final ready = store.chestReady;
    final stars = store.chestStars.clamp(0, Rewards.starsPerChest);
    return Pressable(
      onTap: ready ? onOpen : null,
      child: GlowCard(
        tint: Gold.main,
        strength: ready ? 1 : 0.45,
        padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
        child: Row(
          children: [
            Icon(
              Icons.redeem_rounded,
              size: 40,
              color: Gold.main,
              shadows: [
                if (ready)
                  Shadow(color: Gold.main.withValues(alpha: 0.7), blurRadius: 18),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.chestTitle,
                          style: boldText(16, AppColors.ink),
                        ),
                      ),
                      const Icon(Icons.star_rounded, size: 15, color: Gold.main),
                      const SizedBox(width: 3),
                      Text(
                        '$stars/${Rewards.starsPerChest}',
                        style: boldText(12, Gold.light),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Bar(value: stars / Rewards.starsPerChest, color: Gold.main),
                  const SizedBox(height: 6),
                  Text(
                    ready
                        ? l.chestReady
                        : l.chestToGo(Rewards.starsPerChest - stars),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: ready ? Gold.light : AppColors.muted,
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

/// A thin bar that fills from the left.
class Bar extends StatelessWidget {
  const Bar({super.key, required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Container(
          height: 7,
          color: AppColors.ink.withValues(alpha: 0.10),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0),
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  colors: [color, Color.lerp(color, Colors.white, 0.35)!],
                ),
              ),
            ),
          ),
        ),
      );
}
