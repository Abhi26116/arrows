import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:arrows_game/l10n/app_localizations.dart';

import '../audio/sfx.dart';
import '../data/progress_store.dart';
import '../logic/block_catalog.dart';
import '../logic/block_puzzle.dart';
import '../logic/endless_levels.dart';
import '../logic/game_controller.dart';
import '../logic/rewards.dart';
import '../models/block_arrow.dart';
import '../services/ads_service.dart';
import '../services/analytics_service.dart';
import '../theme/app_theme.dart';
import '../theme/block_worlds.dart';
import '../widgets/app_chrome.dart';
import '../widgets/block_backdrop.dart';
import '../widgets/block_board.dart';
import '../widgets/celebration.dart';
import '../widgets/game_chrome.dart';
import '../widgets/reward_panels.dart';

/// Plays one level of the 3D mode. Hearts, hints, stars, ads and every panel
/// work as they do on the 2D boards; only the board itself is different.
class BlockGameScreen extends StatefulWidget {
  const BlockGameScreen({super.key, required this.levelId, this.customLevel});

  final int levelId;

  /// Played instead of the catalog's level, for tests.
  final BlockLevel? customLevel;

  @override
  State<BlockGameScreen> createState() => _BlockGameScreenState();
}

class _BlockGameScreenState extends State<BlockGameScreen> {
  final _board = GlobalKey<BlockBoardState>();
  final _look = ValueNotifier(Offset.zero);
  late final _world = BlockWorld.of(EndlessLevels.worldOf(widget.levelId));
  late BlockSession _session;
  int? _hintId;
  int _hintsUsed = 0;
  bool _over = false;

  /// Blocks sent off one after another without a miss or a long pause.
  int _streak = 0;
  int _bestStreak = 0;
  final _sinceClear = Stopwatch();
  static const _streakPause = Duration(milliseconds: 2500);

  BlockLevel get _level =>
      widget.customLevel ?? BlockCatalog.byId(widget.levelId);

  Map<String, Object?> get _eventProps => {'mode': '3d', 'level': _level.id};

  @override
  void initState() {
    super.initState();
    AppStore.instance.addListener(_onStoreChanged);
    _load();
  }

  @override
  void dispose() {
    AppStore.instance.removeListener(_onStoreChanged);
    _look.dispose();
    super.dispose();
  }

  /// Hints bought or earned elsewhere land in the store; the badge follows.
  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  void _load() {
    _session = BlockSession(_level);
    _hintId = null;
    _hintsUsed = 0;
    _over = false;
    _streak = _bestStreak = 0;
    Analytics.instance.track('level_start', _eventProps);
  }

  BlockMove _onTapBlock(int id) {
    if (_over || _session.isWon || _session.isOutOfLives) {
      return const BlockMove(MoveResult.invalid);
    }
    final move = _session.tap(id);
    if (move.result == MoveResult.blocked) {
      _streak = 0;
      SoundService.instance.play(Sfx.blocked);
      SoundService.instance.hapticHeavy();
    } else {
      if (_sinceClear.elapsed > _streakPause) _streak = 0;
      _streak++;
      _bestStreak = math.max(_bestStreak, _streak);
      _sinceClear
        ..reset()
        ..start();
      SoundService.instance.playPop(_streak);
      SoundService.instance.hapticSelection();
    }
    setState(() {
      if (id == _hintId) _hintId = null;
    });
    return move;
  }

  /// Nothing is moving any more, so a finished board can be called finished.
  void _onSettled() {
    if (_over || !(_session.isWon || _session.isOutOfLives)) return;
    setState(() => _over = true);
    _session.isWon ? _win() : _gameOver();
  }

  Future<void> _win() async {
    final l = AppLocalizations.of(context);
    final stars = _session.lives.clamp(1, PlaySession.maxLives);
    SoundService.instance.play(Sfx.win);
    SoundService.instance.hapticMedium();
    final navigator = Navigator.of(context);
    var coins = 0;
    if (widget.customLevel == null) {
      coins = await AppStore.instance.completeLevel3d(
        widget.levelId,
        stars: stars,
      );
    }
    await AppStore.instance.recordPlay(
      PlayResult(
        stars: stars,
        pieces: _session.total,
        bestStreak: _bestStreak,
        hints: _hintsUsed,
        is3d: true,
      ),
    );
    Analytics.instance.track('level_win', {
      ..._eventProps,
      'stars': stars,
      'mistakes': _session.mistakes,
      'hints': _hintsUsed,
    });
    final asked = await maybeAskForRating(stars: stars);
    if (!mounted) return;
    final hasNext = widget.customLevel == null;
    // Made while the stars are coming in, so that Next has nothing to wait for.
    if (hasNext) BlockCatalog.prepare(widget.levelId + 1);
    await showGamePanel(
      context,
      WinPanel(
        title: l.gameCleared,
        subtitle: _level.label,
        mistakes: _session.mistakes,
        hints: _hintsUsed,
        stars: stars,
        coins: coins,
        hasNext: hasNext,
        onReplay: () {
          Navigator.pop(context);
          setState(_load);
        },
        onNext: () {
          Navigator.pop(context);
          if (hasNext) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BlockGameScreen(levelId: widget.levelId + 1),
              ),
            );
          } else {
            Navigator.pop(context);
          }
        },
      ),
      behind: Confetti(
        colors: [
          for (var axis = 0; axis < 3; axis++) AppColors.blockColor(axis),
          AppColors.accent,
          _world.bright,
        ],
      ),
    );
    await afterWin(navigator, askedForRating: asked);
  }

  Future<void> _gameOver() async {
    final l = AppLocalizations.of(context);
    Analytics.instance.track('level_fail', {
      ..._eventProps,
      'cleared': _session.cleared,
      'total': _session.total,
    });
    await showGamePanel(
      context,
      OutOfHeartsPanel(
        cleared: _session.cleared,
        total: _session.total,
        onExtraHeart: () async {
          final earned = await AdsService.instance.showRewardedForExtraLife();
          Analytics.instance.track('extra_life', {
            ..._eventProps,
            'earned': earned ? 'yes' : 'no',
          });
          if (!mounted) return;
          if (!earned) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l.gameNoAdReady)));
            return;
          }
          Navigator.pop(context);
          setState(() {
            _session.grantLife();
            _over = false;
          });
        },
        onQuit: () {
          Navigator.pop(context);
          Navigator.pop(context);
        },
        onRetry: () {
          Navigator.pop(context);
          setState(_load);
        },
      ),
    );
  }

  /// Same terms as a 2D board: the first hint is free, the rest come out of
  /// the bonus stock, and an empty stock offers an ad or a pack.
  Future<void> _hint() async {
    if (_over || _session.isWon) return;
    // Tapping again while one is showing brings it back into view instead of
    // spending another.
    final showing = _hintId;
    if (showing != null) {
      _board.currentState?.reveal([showing]);
      return;
    }

    String source;
    if (_hintsUsed == 0) {
      source = 'free';
    } else if (await AppStore.instance.consumeBonusHint()) {
      source = 'bonus';
    } else {
      if (!mounted || !await refillHints(context)) return;
      if (!await AppStore.instance.consumeBonusHint()) return;
      source = 'ad';
    }
    if (!mounted) return;

    Analytics.instance.track('hint', {..._eventProps, 'source': source});
    SoundService.instance.play(Sfx.hint);
    SoundService.instance.hapticLight();
    setState(() {
      _hintId = _board.currentState?.reveal(_session.clearableIds());
      _hintsUsed++;
    });
  }

  Future<void> _confirmRestart() async {
    SoundService.instance.hapticSelection();
    if (_session.moves > 0 || _session.mistakes > 0) {
      if (!await confirmRestart(context) || !mounted) return;
      SoundService.instance.hapticMedium();
    }
    setState(_load);
  }

  /// The three things there are to know, one to a level.
  String? _tip(AppLocalizations l) => switch (_level.id) {
    1 => l.blocksTipTap,
    2 => l.blocksTipTurn,
    3 => l.blocksTipMarks,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tip = _tip(l);
    return PopScope(
      canPop: _over || (_session.moves == 0 && _session.mistakes == 0),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await confirmLeave(context)) navigator.pop();
      },
      child: Scaffold(
        body: BlockBackdrop(
          world: _world,
          look: _look,
          child: SafeArea(
            child: Column(
              children: [
                GameHeader(
                  title: _level.difficulty,
                  subtitle: '3D · ${l.gameLevelNumber(_level.id)}',
                  lives: _session.lives,
                  left: [
                    CircleIconButton(
                      icon: Icons.play_arrow_rounded,
                      flipped: true,
                      tooltip: l.tooltipBack,
                      onTap: () => Navigator.maybePop(context),
                    ),
                  ],
                  right: CircleIconButton(
                    icon: Icons.cleaning_services_rounded,
                    tooltip: l.gameTooltipRestart,
                    onTap: _over ? null : _confirmRestart,
                  ),
                ),
                BoardProgress(cleared: _session.cleared, total: _session.total),
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      BlockBoard(
                        key: _board,
                        session: _session,
                        world: _world,
                        look: _look,
                        hintId: _hintId,
                        onTapBlock: _onTapBlock,
                        onSettled: _onSettled,
                      ),
                      Align(
                        alignment: Alignment.topCenter,
                        child: ComboBadge(count: _streak, color: _world.bright),
                      ),
                    ],
                  ),
                ),
                // Under the board rather than over it: the shape can fill its
                // space at any angle, and a button on top of a block would
                // take the taps meant for it.
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: tip == null
                            ? const SizedBox.shrink()
                            : Text(
                                tip,
                                style: TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 15,
                                  height: 1.35,
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      CircleIconButton(
                        icon: Icons.threed_rotation_rounded,
                        tooltip: l.blocksResetView,
                        onTap: () => _board.currentState?.resetView(),
                      ),
                      const SizedBox(width: 12),
                      HintButton(
                        ready:
                            (_hintsUsed == 0 ? 1 : 0) +
                            AppStore.instance.bonusHints,
                        tooltip: l.gameTooltipHint,
                        onTap: _over ? null : _hint,
                      ),
                    ],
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
