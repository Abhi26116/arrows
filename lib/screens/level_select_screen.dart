import 'package:flutter/material.dart';
import 'package:arrows_game/l10n/app_localizations.dart';

import '../audio/sfx.dart';
import '../data/progress_store.dart';
import '../logic/level_generator.dart';
import '../theme/app_theme.dart';
import '../widgets/app_chrome.dart';
import '../widgets/arrow_glyph.dart';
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
  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;

    // Only ever show a little way past the player's frontier — the list must
    // not expose how many levels the game actually holds.
    final frontierLevel = store.maxUnlocked.clamp(1, LevelCatalog.count);
    final frontier =
        (store.maxUnlocked + _lookahead).clamp(1, LevelCatalog.count);
    final packs = LevelCatalog.packs
        .where((p) => p.startId <= frontier)
        .toList(growable: false);

    return Scaffold(
      body: AtmosphereBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeader(
                title: AppLocalizations.of(context).levelsTitle,
                trailing: Row(
                  children: [
                    Icon(Icons.star_rounded,
                        size: 18, color: AppColors.accentSoft),
                    const SizedBox(width: 4),
                    Text(
                      '${store.totalStars}',
                      style: TextStyle(
                        fontFamily: 'DMSans',
                        fontVariations: const [FontVariation('wght', 700)],
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: AppColors.accentSoft,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: packs.length + 1,
                  itemBuilder: (context, packIndex) {
                    if (packIndex == packs.length) {
                      return const _MoreAhead();
                    }
                    final pack = packs[packIndex];
                    // Ids only: a tile needs its number and stars, never the
                    // board, so nothing here generates a level.
                    final packLevels = [
                      for (var id = pack.startId;
                          id <= pack.endId && id <= frontier;
                          id++)
                        id,
                    ];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 10),
                          child: Text(
                            pack.name,
                            style: TextStyle(
                              fontFamily: 'DMSans',
                              fontVariations: const [
                                FontVariation('wght', 700)
                              ],
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.muted,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.92,
                          ),
                          itemCount: packLevels.length,
                          itemBuilder: (context, index) {
                            final levelId = packLevels[index];
                            final unlocked = store.isUnlocked(levelId);
                            final stars = store.starsFor(levelId);
                            return LevelTile(
                              id: levelId,
                              unlocked: unlocked,
                              isCurrent: unlocked && levelId == frontierLevel,
                              stars: stars,
                              onTap: unlocked
                                  ? () async {
                                      SoundService.instance.play(Sfx.tap);
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              GameScreen(levelId: levelId),
                                        ),
                                      );
                                      if (mounted) setState(() {});
                                    }
                                  : null,
                            );
                          },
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
}

/// Footer so the visible end of the list never reads as the end of the game.
class _MoreAhead extends StatelessWidget {
  const _MoreAhead();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: Column(
        children: [
          Icon(Icons.more_horiz_rounded, color: AppColors.muted, size: 22),
          const SizedBox(height: 6),
          Text(
            'More open up as you clear levels',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
