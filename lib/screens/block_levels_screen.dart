import 'package:flutter/material.dart';
import 'package:arrows_game/l10n/app_localizations.dart';

import '../audio/sfx.dart';
import '../data/progress_store.dart';
import '../logic/block_catalog.dart';
import '../theme/app_theme.dart';
import '../widgets/app_chrome.dart';
import '../widgets/arrow_glyph.dart';
import '../widgets/level_tile.dart';
import 'block_game_screen.dart';

/// The levels of the 3D mode.
class BlockLevelsScreen extends StatelessWidget {
  const BlockLevelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final store = AppStore.instance;
        return Scaffold(
          body: AtmosphereBackground(
            child: SafeArea(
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
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.92,
                          ),
                      itemCount: BlockCatalog.count,
                      itemBuilder: (context, index) {
                        final id = index + 1;
                        final unlocked = store.isUnlocked3d(id);
                        return LevelTile(
                          id: id,
                          unlocked: unlocked,
                          isCurrent: id == store.maxUnlocked3d,
                          stars: store.starsFor3d(id),
                          onTap: !unlocked
                              ? null
                              : () {
                                  SoundService.instance.play(Sfx.tap);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          BlockGameScreen(levelId: id),
                                    ),
                                  );
                                },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
