import 'package:flutter/material.dart';
import 'package:arrows_game/l10n/app_localizations.dart';

import '../audio/sfx.dart';
import '../data/progress_store.dart';
import '../logic/block_catalog.dart';
import '../logic/endless_levels.dart';
import '../theme/app_theme.dart';
import '../theme/block_worlds.dart';
import '../widgets/app_chrome.dart';
import '../widgets/block_backdrop.dart';
import '../widgets/coin.dart';
import '../widgets/level_tile.dart';
import '../widgets/shape_preview.dart';
import 'block_game_screen.dart';

/// The levels of the 3D mode: the next one to play on top, and under it every
/// world there is. The list has no end, just like the levels.
class BlockLevelsScreen extends StatefulWidget {
  const BlockLevelsScreen({super.key});

  @override
  State<BlockLevelsScreen> createState() => _BlockLevelsScreenState();
}

class _BlockLevelsScreenState extends State<BlockLevelsScreen> {
  static const double _tileGap = 10, _side = 20, _worldHead = 44;
  static const int _perRow = 5;

  final _look = ValueNotifier(const Offset(0, 0.25));
  ScrollController? _scroll;
  double _worldHeight = 0;

  @override
  void dispose() {
    _scroll?.dispose();
    _look.dispose();
    super.dispose();
  }

  /// Opens on the world being played, however far down that is.
  ScrollController _scrollFor(double worldHeight, int world) {
    if (_scroll == null) {
      _worldHeight = worldHeight;
      _scroll = ScrollController(initialScrollOffset: (world - 1) * worldHeight)
        ..addListener(
          () => _look.value = Offset(0, 0.25 + _scroll!.offset * 0.0012),
        );
    } else if (_worldHeight != worldHeight) {
      // Turned on its side: stay at the same world.
      final at = _scroll!.hasClients ? _scroll!.offset / _worldHeight : 0.0;
      _worldHeight = worldHeight;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll!.hasClients) _scroll!.jumpTo(at * worldHeight);
      });
    }
    return _scroll!;
  }

  void _play(int id) {
    SoundService.instance.play(Sfx.tap);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BlockGameScreen(levelId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final store = AppStore.instance;
        final next = store.maxUnlocked3d;
        final world = EndlessLevels.worldOf(next);
        return Scaffold(
          body: BlockBackdrop(
            world: BlockWorld.of(world),
            look: _look,
            child: SafeArea(
              bottom: false,
              child: ContentBounds(
                child: Column(
                  children: [
                    AppHeader(
                      title: l.nav3d,
                      trailing: Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: AppColors.accentSoft,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${store.totalStars3d}',
                            style: boldText(16, AppColors.accentSoft),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final tile =
                              (box.maxWidth -
                                  2 * _side -
                                  (_perRow - 1) * _tileGap) /
                              _perRow;
                          final worldHeight =
                              _worldHead + 2 * tile + _tileGap + 22;
                          return Column(
                            children: [
                              _NextLevel(
                                id: next,
                                height: (box.maxHeight * 0.32).clamp(130, 260),
                                onPlay: () => _play(next),
                              ),
                              Expanded(
                                child: ListView.builder(
                                  controller: _scrollFor(worldHeight, world),
                                  padding: EdgeInsets.fromLTRB(
                                    _side,
                                    0,
                                    _side,
                                    MediaQuery.paddingOf(context).bottom,
                                  ),
                                  itemExtent: worldHeight,
                                  itemBuilder: (context, i) => _WorldBlock(
                                    number: i + 1,
                                    headHeight: _worldHead,
                                    tile: tile,
                                    gap: _tileGap,
                                    onPlay: _play,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The board to play next, turning on its table beside a button to start it.
class _NextLevel extends StatelessWidget {
  const _NextLevel({
    required this.id,
    required this.height,
    required this.onPlay,
  });

  final int id;
  final double height;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final level = BlockCatalog.byId(id);
    final world = BlockWorld.of(EndlessLevels.worldOf(id));
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      child: Semantics(
        button: true,
        label: l.gameLevelNumber(id),
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onPlay,
          child: Container(
            height: height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  world.glow.withValues(alpha: 0.50),
                  world.far.withValues(alpha: 0.28),
                ],
              ),
              border: Border.all(
                color: world.bright.withValues(alpha: 0.55),
                width: 1.4,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 11,
                  child: ShapePreview(level: level, world: world),
                ),
                Expanded(
                  flex: 9,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 12, 18, 12),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l.gameLevelNumber(id),
                            style: boldText(12, world.bright, spacing: 1.6),
                          ),
                          const SizedBox(height: 2),
                          Text(level.label, style: boldText(20, AppColors.ink)),
                          const SizedBox(height: 2),
                          Text(
                            level.difficulty,
                            style: TextStyle(
                              color: AppColors.ink.withValues(alpha: 0.7),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: world.bright,
                              boxShadow: [
                                BoxShadow(
                                  color: world.bright.withValues(alpha: 0.5),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.play_arrow_rounded,
                              size: 38,
                              color: world.deep,
                            ),
                          ),
                        ],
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

/// One world of the list: its name, its stars and its ten levels.
class _WorldBlock extends StatelessWidget {
  const _WorldBlock({
    required this.number,
    required this.headHeight,
    required this.tile,
    required this.gap,
    required this.onPlay,
  });

  final int number;
  final double headHeight;
  final double tile;
  final double gap;
  final void Function(int id) onPlay;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = AppStore.instance;
    final world = BlockWorld.of(number);
    final first = (number - 1) * EndlessLevels.worldSize + 1;
    final open = store.isUnlocked3d(first);
    var stars = 0;
    for (var i = 0; i < EndlessLevels.worldSize; i++) {
      stars += store.starsFor3d(first + i);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: headHeight,
          child: LevelsHeading(
            name: l.blocksWorld(number),
            tint: open ? world.bright : AppColors.muted,
            stars: open ? '$stars/${EndlessLevels.worldSize * 3}' : null,
          ),
        ),
        for (var row = 0; row < 2; row++)
          Padding(
            padding: EdgeInsets.only(bottom: row == 0 ? gap : 0),
            child: Row(
              children: [
                for (var i = 0; i < 5; i++) ...[
                  if (i > 0) SizedBox(width: gap),
                  _tileFor(first + row * 5 + i, world),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _tileFor(int id, BlockWorld world) {
    final store = AppStore.instance;
    return LevelTile(
      id: id,
      size: tile,
      world: world,
      unlocked: store.isUnlocked3d(id),
      isCurrent: id == store.maxUnlocked3d,
      stars: store.starsFor3d(id),
      boss: EndlessLevels.isBoss(id),
      onTap: () => onPlay(id),
    );
  }
}
