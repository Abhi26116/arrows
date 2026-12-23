import 'dart:math' as math;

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
                            style: _bold(16, AppColors.accentSoft),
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

TextStyle _bold(double size, Color color, {double spacing = 0}) => TextStyle(
  fontFamily: 'DMSans',
  fontVariations: const [FontVariation('wght', 700)],
  fontWeight: FontWeight.w700,
  fontSize: size,
  letterSpacing: spacing,
  color: color,
);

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
                            style: _bold(12, world.bright, spacing: 1.6),
                          ),
                          const SizedBox(height: 2),
                          Text(level.label, style: _bold(20, AppColors.ink)),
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
    final tint = open ? world.bright : AppColors.muted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: headHeight,
          child: Row(
            children: [
              Text(l.blocksWorld(number), style: _bold(15, tint, spacing: 1.8)),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        tint.withValues(alpha: 0.5),
                        tint.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              if (open) ...[
                const SizedBox(width: 12),
                Icon(Icons.star_rounded, size: 15, color: tint),
                const SizedBox(width: 3),
                Text(
                  '$stars/${EndlessLevels.worldSize * 3}',
                  style: _bold(12, tint),
                ),
              ],
            ],
          ),
        ),
        for (var row = 0; row < 2; row++)
          Padding(
            padding: EdgeInsets.only(bottom: row == 0 ? gap : 0),
            child: Row(
              children: [
                for (var i = 0; i < 5; i++) ...[
                  if (i > 0) SizedBox(width: gap),
                  _Tile(
                    id: first + row * 5 + i,
                    size: tile,
                    world: world,
                    onPlay: onPlay,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// A level as a raised key in the colour of its world.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.id,
    required this.size,
    required this.world,
    required this.onPlay,
  });

  final int id;
  final double size;
  final BlockWorld world;
  final void Function(int id) onPlay;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final open = store.isUnlocked3d(id);
    final current = id == store.maxUnlocked3d;
    final stars = store.starsFor3d(id);
    final boss = EndlessLevels.isBoss(id);
    final radius = BorderRadius.circular(size * 0.26);
    final Color top, bottom, edge, ink;
    if (current) {
      top = Color.lerp(world.bright, Colors.white, 0.25)!;
      bottom = world.bright;
      edge = Color.lerp(world.glow, Colors.black, 0.25)!;
      ink = world.deep;
    } else if (open) {
      top = Color.lerp(world.glow, Colors.white, 0.12)!;
      bottom = Color.lerp(world.glow, Colors.black, 0.18)!;
      edge = Color.lerp(world.glow, Colors.black, 0.62)!;
      ink = Colors.white;
    } else {
      top = AppColors.surfaceHigh.withValues(alpha: 0.55);
      bottom = AppColors.surface.withValues(alpha: 0.55);
      edge = Colors.black.withValues(alpha: 0.35);
      ink = AppColors.muted.withValues(alpha: 0.75);
    }

    final Widget inside = !open
        ? Icon(
            boss ? Icons.workspace_premium_rounded : Icons.lock_rounded,
            size: size * 0.34,
            color: ink,
          )
        : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (boss)
                Icon(
                  Icons.workspace_premium_rounded,
                  size: size * 0.24,
                  color: ink,
                ),
              SizedBox(
                height: size * 0.38,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('$id', style: _bold(size * 0.32, ink)),
                ),
              ),
              if (stars > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        Icons.star_rounded,
                        size: size * 0.19,
                        color: i < stars
                            ? const Color(0xFFFFD75E)
                            : Colors.black.withValues(alpha: 0.35),
                      ),
                  ],
                ),
            ],
          );

    return Semantics(
      button: open,
      label: '$id',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: open ? () => onPlay(id) : null,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: radius,
            color: edge,
            boxShadow: current
                ? [
                    BoxShadow(
                      color: world.bright.withValues(alpha: 0.55),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          padding: EdgeInsets.only(bottom: math.max(3, size * 0.07)),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [top, bottom],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: open ? 0.20 : 0.05),
              ),
            ),
            child: Center(child: inside),
          ),
        ),
      ),
    );
  }
}
