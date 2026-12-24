import 'dart:math' as math;

import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import '../data/progress_store.dart';
import '../logic/level_generator.dart';
import '../theme/app_theme.dart';
import '../theme/block_worlds.dart';
import '../widgets/app_chrome.dart';
import '../widgets/arrow_glyph.dart';
import '../widgets/coin.dart';
import '../widgets/level_tile.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

/// Levels shown beyond the furthest unlocked one.
const int _lookahead = 6;

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  static const int _perRow = 5;
  static const double _side = 20, _gap = 10, _head = 46, _foot = 18;

  /// Room for the line at the very end.
  static const double _tail = 84;

  final _here = GlobalKey();
  ScrollController? _scroll;

  /// The pack the list opens on. Kept while the screen is up: the list grows
  /// away from it in both directions, and moving it would make everything jump.
  late final int _home = _packs.indexWhere((p) => _current <= p.endId);

  static List<LevelPack> get _packs => LevelCatalog.packs;
  static int get _current =>
      AppStore.instance.maxUnlocked.clamp(1, LevelCatalog.count);

  /// The list must not give away how many levels the game holds, so it only
  /// ever goes a little way past the player.
  static int get _frontier => (AppStore.instance.maxUnlocked + _lookahead)
      .clamp(1, LevelCatalog.count);

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  static int _shown(LevelPack p) => math.min(p.endId, _frontier) - p.startId + 1;

  double _height(LevelPack p, double tile) =>
      _head + (_shown(p) / _perRow).ceil() * (tile + _gap) + _foot;

  /// Puts the level to play next in view, a third of the way down.
  ScrollController _scrollFor(double tile, double viewport) {
    if (_scroll != null) return _scroll!;
    final pack = _packs[_home];
    final row = (_current - pack.startId) ~/ _perRow;
    final below = [
      for (final p in _packs.skip(_home))
        if (p.startId <= _frontier) _height(p, tile),
    ].fold(_tail, (a, b) => a + b);
    var at = _head + row * (tile + _gap) - viewport * 0.36;
    at = math.min(at, below - viewport);
    final above = [
      for (final p in _packs.take(_home)) _height(p, tile),
    ].fold(0.0, (a, b) => a + b);
    return _scroll = ScrollController(initialScrollOffset: math.max(at, -above));
  }

  Future<void> _play(int id) async {
    SoundService.instance.play(Sfx.tap);
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GameScreen(levelId: id)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = AppStore.instance;
    final after = [
      for (final (i, p) in _packs.indexed)
        if (i > _home && p.startId <= _frontier) i,
    ];
    return Scaffold(
      body: AtmosphereBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              AppHeader(
                title: l.levelsTitle,
                trailing: Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: AppColors.accentSoft,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${store.totalStars}',
                      style: boldText(16, AppColors.accentSoft),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final tile =
                        (box.maxWidth - 2 * _side - (_perRow - 1) * _gap) /
                            _perRow;
                    return CustomScrollView(
                      controller: _scrollFor(tile, box.maxHeight),
                      center: _here,
                      slivers: [
                        SliverList.builder(
                          itemCount: _home,
                          itemBuilder: (context, i) => _pack(_home - 1 - i, tile),
                        ),
                        SliverToBoxAdapter(
                          key: _here,
                          child: _pack(_home, tile),
                        ),
                        for (final i in after)
                          SliverToBoxAdapter(child: _pack(i, tile)),
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: _tail + MediaQuery.paddingOf(context).bottom,
                            child: const _MoreAhead(),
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
    );
  }

  /// One pack. Ids only: a tile needs its number and stars, never the board, so
  /// nothing here generates a level.
  Widget _pack(int index, double tile) {
    final store = AppStore.instance;
    final pack = _packs[index];
    final world = BlockWorld.of(index + 1);
    final count = _shown(pack);
    var stars = 0;
    for (var id = pack.startId; id <= pack.endId; id++) {
      stars += store.starsFor(id);
    }
    final open = store.isUnlocked(pack.startId);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _side),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: _head,
            child: LevelsHeading(
              name: pack.name,
              tint: open ? world.bright : AppColors.muted,
              stars: open ? '$stars' : null,
            ),
          ),
          for (var row = 0; row * _perRow < count; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: _gap),
              child: Row(
                children: [
                  for (var i = row * _perRow;
                      i < math.min(count, (row + 1) * _perRow);
                      i++)
                    Padding(
                      padding: EdgeInsets.only(left: i % _perRow == 0 ? 0 : _gap),
                      child: () {
                        final id = pack.startId + i;
                        return LevelTile(
                          id: id,
                          size: tile,
                          world: world,
                          unlocked: store.isUnlocked(id),
                          isCurrent: store.isUnlocked(id) && id == _current,
                          stars: store.starsFor(id),
                          onTap: () => _play(id),
                        );
                      }(),
                    ),
                ],
              ),
            ),
          const SizedBox(height: _foot),
        ],
      ),
    );
  }
}

/// Footer so the visible end of the list never reads as the end of the game.
class _MoreAhead extends StatelessWidget {
  const _MoreAhead();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(Icons.more_horiz_rounded, color: AppColors.muted, size: 22),
        const SizedBox(height: 4),
        Text(
          AppLocalizations.of(context).levelsMore,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    );
  }
}
