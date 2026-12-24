import 'dart:async';
import 'dart:math' as math;

import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart' hide Direction;

import '../audio/sfx.dart';
import '../config/app_config.dart';
import '../data/progress_store.dart';
import '../logic/block_catalog.dart';
import '../logic/daily_challenge.dart';
import '../logic/level_generator.dart';
import '../models/block_arrow.dart';
import '../models/direction.dart';
import '../models/level.dart';
import '../services/analytics_service.dart';
import '../services/update_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ad_banner.dart';
import '../widgets/app_chrome.dart';
import '../widgets/arrow_glyph.dart';
import '../widgets/coin.dart';
import '../widgets/home_cards.dart';
import '../widgets/reward_panels.dart';
import 'block_levels_screen.dart';
import 'daily_history_screen.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';
import 'level_select_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';
import 'themes_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// The boards on show. Making one takes a moment, so they come in after the
  /// screen is up.
  LevelData? _next;
  BlockLevel? _next3d;
  Timer? _soon;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _onFirstFrame());
    _soon = Timer(const Duration(milliseconds: 260), _fetchBoards);
  }

  @override
  void dispose() {
    _soon?.cancel();
    super.dispose();
  }

  int get _nextId => AppStore.instance.maxUnlocked.clamp(1, LevelCatalog.count);

  Future<void> _fetchBoards() async {
    if (!mounted) return;
    setState(() => _next = LevelCatalog.byId(_nextId));
    final id = AppStore.instance.maxUnlocked3d;
    if (_next3d?.id == id) return;
    await BlockCatalog.prepare(id);
    if (mounted) setState(() => _next3d = BlockCatalog.byId(id));
  }

  Future<void> _onFirstFrame() async {
    await _maybeShowOnboarding();
    if (mounted) await _maybeOfferUpdate();
    if (mounted) await _maybeShowGift();
  }

  /// Today's gift opens by itself, once a day, for anyone who has played
  /// before. Closed without opening it, it waits behind its button.
  Future<void> _maybeShowGift() async {
    final store = AppStore.instance;
    if (AppConfig.screenshotMode || !store.giftReady) return;
    if (store.clearedAnywhere == 0) return;
    await Future<void>.delayed(const Duration(milliseconds: 500));
    // Not on top of a board the player has already gone on to.
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
    await showGift(context);
  }

  /// The rules, once. There is no language step in front of them: the app
  /// starts in the phone's own language, which is the one the player reads,
  /// and Settings > Language is there for anyone who wants another.
  Future<void> _maybeShowOnboarding() async {
    final store = AppStore.instance;
    if (store.seenHowTo) {
      if (mounted) setState(() {});
      return;
    }
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const HowToPlayScreen(fromOnboarding: true),
      ),
    );
    if (mounted) setState(() {});
  }

  /// Checked on the home screen rather than at launch: it is a network call,
  /// and it must never be the reason the game is slow to open.
  Future<void> _maybeOfferUpdate() async {
    if (!await UpdateService.instance.check()) return;
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final version = UpdateService.instance.available;
    final update = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l.updateTitle,
          style: TextStyle(
            fontFamily: 'DMSans',
            fontVariations: const [FontVariation('wght', 700)],
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        content: Text(
          l.updateBody(version ?? ''),
          style: TextStyle(color: AppColors.muted, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:
                Text(l.updateLater, style: TextStyle(color: AppColors.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.updateNow),
          ),
        ],
      ),
    );
    if (update == true) {
      await UpdateService.instance.start();
    } else {
      await UpdateService.instance.declined();
    }
  }

  Future<void> _open(Widget page) async {
    SoundService.instance.play(Sfx.tap);
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) await _fetchBoards();
  }

  Future<void> _openDaily() => _open(
        GameScreen(customLevel: DailyChallenge.levelForToday(), isDaily: true),
      );

  Future<void> _collectMission(int index) async {
    final store = AppStore.instance;
    final prize = await store.claimMission(index);
    if (prize.isEmpty) return;
    Analytics.instance.track('mission', {
      'all': store.missions.every((m) => m.claimed) ? 'yes' : 'no',
    });
    if (!mounted) return;
    if (store.missions.every((m) => m.claimed)) {
      await showPrize(
        context,
        AppLocalizations.of(context).homeMissionsDone,
        prize,
      );
    } else {
      SoundService.instance.play(Sfx.star);
      SoundService.instance.hapticLight();
    }
  }

  Future<void> _openChest() async {
    final prize = await AppStore.instance.openChest();
    Analytics.instance.track('chest');
    if (mounted) {
      await showPrize(context, AppLocalizations.of(context).chestTitle, prize);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) => _buildHome(context),
    );
  }

  static const double _gap = 12;

  Widget _buildHome(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = AppStore.instance;
    final id3d = store.maxUnlocked3d;
    // Missions and the chest mean nothing yet to someone who has not played.
    final started = store.clearedAnywhere > 0;
    // The two half cards keep one height, and grow with the player's text size.
    final half = math.max(
      156.0,
      96 + MediaQuery.textScalerOf(context).scale(60),
    );
    final cards = <Widget>[
      const _Title(),
      PlayCard(
        id: _nextId,
        level: _next?.id == _nextId ? _next : null,
        onPlay: () => _open(GameScreen(levelId: _nextId)),
      ),
      Row(
        children: [
          Expanded(
            child: BlocksCard(
              id: id3d,
              level: _next3d?.id == id3d ? _next3d : null,
              height: half,
              onPlay: () => _open(const BlockLevelsScreen()),
            ),
          ),
          const SizedBox(width: _gap),
          Expanded(
            child: DailyCard(
              height: half,
              onPlay: _openDaily,
              onSave: () => offerSaveStreak(context),
            ),
          ),
        ],
      ),
      if (started) ...[
        MissionsCard(onCollect: _collectMission),
        ChestCard(onOpen: _openChest),
      ],
      Row(
        children: [
          _Quick(
            icon: Icons.grid_view_rounded,
            label: l.navLevels,
            onTap: () => _open(const LevelSelectScreen()),
          ),
          _Quick(
            icon: Icons.palette_outlined,
            label: l.navThemes,
            onTap: () => _open(const ThemesScreen()),
          ),
          _Quick(
            icon: Icons.calendar_month_rounded,
            label: l.navStreak,
            onTap: () => _open(const DailyHistoryScreen()),
          ),
          _Quick(
            icon: Icons.help_outline_rounded,
            label: l.navHowTo,
            onTap: () => _open(const HowToPlayScreen()),
          ),
        ],
      ),
    ];

    return Scaffold(
      body: AtmosphereBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: CoinPill(
                          coins: store.coins,
                          onTap: () => _open(const ShopScreen()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _GiftButton(
                      ready: store.giftReady,
                      tooltip: l.giftTitle,
                      onTap: () => showGift(context),
                    ),
                    const SizedBox(width: 10),
                    CircleIconButton(
                      icon: Icons.shopping_bag_outlined,
                      tooltip: l.tooltipShop,
                      size: 44,
                      onTap: () => _open(const ShopScreen()),
                    ),
                    const SizedBox(width: 10),
                    CircleIconButton(
                      icon: Icons.settings_rounded,
                      tooltip: l.tooltipSettings,
                      size: 44,
                      onTap: () => _open(const SettingsScreen()),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                    child: ConstrainedBox(
                      // Room to spare on a tall screen goes between the cards
                      // and not in a heap at the bottom.
                      constraints: BoxConstraints(
                        minHeight: math.max(0, box.maxHeight - 14),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          for (final (i, card) in cards.indexed)
                            Padding(
                              padding: EdgeInsets.only(top: i == 0 ? 0 : _gap),
                              child: card,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const AdBannerSlot(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The name of the game, in the two colours of the theme.
class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ArrowGlyph(
              direction: Direction.left,
              color: AppColors.arrowLine,
              size: 34,
              glow: true,
            ),
            const SizedBox(width: 14),
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (rect) => LinearGradient(
                colors: [
                  AppColors.arrowLine,
                  AppColors.ink,
                  AppColors.accentSoft,
                ],
              ).createShader(rect),
              child: Text(
                'ARROWS',
                maxLines: 1,
                softWrap: false,
                style: boldText(44, AppColors.ink, spacing: 3),
              ),
            ),
            const SizedBox(width: 14),
            ArrowGlyph(
              direction: Direction.right,
              color: AppColors.accent,
              size: 34,
              glow: true,
            ),
          ],
        ),
      ).animate().fadeIn(duration: 450.ms).slideY(
            begin: 0.2,
            end: 0,
            curve: Curves.easeOutCubic,
          );
}

/// The gift in the corner. It nods, and wears a dot, while there is one to
/// open.
class _GiftButton extends StatefulWidget {
  const _GiftButton({
    required this.ready,
    required this.tooltip,
    required this.onTap,
  });

  final bool ready;
  final String tooltip;
  final VoidCallback onTap;

  @override
  State<_GiftButton> createState() => _GiftButtonState();
}

class _GiftButtonState extends State<_GiftButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _nod = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  void _update() {
    final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.ready && !calm) {
      if (!_nod.isAnimating) _nod.repeat();
    } else {
      _nod
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(_GiftButton old) {
    super.didUpdateWidget(old);
    _update();
  }

  @override
  void dispose() {
    _nod.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _nod,
            builder: (context, child) {
              // A quick shake, then a long rest.
              final t = _nod.value / 0.25;
              final angle =
                  t >= 1 ? 0.0 : math.sin(t * math.pi * 5) * 0.16 * (1 - t);
              return Transform.rotate(angle: angle, child: child);
            },
            child: CircleIconButton(
              icon: Icons.redeem_rounded,
              accent: widget.ready,
              tooltip: widget.tooltip,
              size: 44,
              onTap: widget.onTap,
            ),
          ),
          if (widget.ready)
            Positioned(
              top: 0,
              right: 0,
              child: IgnorePointer(
                child: Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.danger,
                    border: Border.all(color: AppColors.bgTop, width: 2),
                  ),
                ),
              ),
            ),
        ],
      );
}

class _Quick extends StatelessWidget {
  const _Quick({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: AppColors.surface.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
              child: Column(
                children: [
                  Icon(icon, color: AppColors.ink, size: 23),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
