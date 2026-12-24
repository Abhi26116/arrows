import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import 'package:arrows_game/l10n/app_localizations.dart';

import '../data/progress_store.dart';
import '../logic/game_controller.dart';
import '../logic/level_generator.dart';
import '../logic/rewards.dart';
import '../models/arrow.dart';
import '../models/level.dart';
import '../services/ads_service.dart';
import '../services/analytics_service.dart';
import '../services/leaderboard_service.dart';
import '../services/reminder_service.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../widgets/arrow_glyph.dart';
import '../widgets/app_chrome.dart';
import '../widgets/celebration.dart';
import '../widgets/game_board.dart';
import '../widgets/game_chrome.dart';
import '../widgets/reward_panels.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    this.levelId,
    this.customLevel,
    this.isDaily = false,
  }) : assert(levelId != null || customLevel != null);

  final int? levelId;
  final LevelData? customLevel;
  final bool isDaily;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

/// Gap between the board and the screen edge. Small on purpose: the board is
/// square, so its width is what sizes it on a phone, and every point of
/// padding is a point off every cell.
const double _boardGutter = 4;

/// Height the floating hint and grid buttons need in the bottom-right.
const double _buttonBand = 120;

/// Width the same buttons take in from the right edge — their 16pt margin,
/// the button itself, and a little air before the board.
const double _buttonColumn = 16 + 48 + 8;

/// Where the board sits in the space under the progress bar: how big it is,
/// and how far down that space it starts.
///
/// The board is centred in that space. The one thing allowed to move it off
/// centre is the pair of floating buttons in the bottom-right corner: a board
/// that would run into them is lifted just far enough to clear them, and no
/// further. Shrinking it instead would cost every cell on the board for the
/// sake of the empty space around it.
@visibleForTesting
({double side, double top}) placeBoard(Size space) {
  // The largest square that clears the buttons by ending above them — what a
  // phone has room for, since its board is as wide as the screen.
  final above = math.min(
    space.width - _boardGutter * 2,
    space.height - _boardGutter - _buttonBand,
  );
  // The largest that clears them by staying out of their column, using the
  // full height instead — what a landscape tablet has room for.
  final beside = math.min(
    space.height - _boardGutter * 2,
    space.width - _buttonColumn * 2,
  );
  final side = math.max(0.0, math.max(above, beside));
  final reachesButtons = side > space.width - _buttonColumn * 2;
  final lowest =
      space.height - side - (reachesButtons ? _buttonBand : _boardGutter);
  final top = ((space.height - side) / 2)
      .clamp(_boardGutter, math.max(_boardGutter, lowest))
      .toDouble();
  return (side: side, top: top);
}

class _GameScreenState extends State<GameScreen> {
  late PlaySession _session;
  int? _hintId;
  int? _animatingId;
  List<(int, int)> _animPath = const [];
  ArrowPiece? _animArrow;
  int? _blockedId;
  int _blockedNonce = 0;
  bool _busy = false;
  bool _won = false;
  bool _gameOver = false;
  int _hintsUsed = 0;
  bool _showGrid = false;

  /// Arrows sent off one after another without a miss or a long pause.
  int _streak = 0;
  int _bestStreak = 0;
  final _sinceClear = Stopwatch();
  static const _streakPause = Duration(milliseconds: 2500);

  /// The day a daily board was opened on, which is the day it counts for.
  final String _day = dayKey(DateTime.now());

  LevelData get _level =>
      widget.customLevel ?? LevelCatalog.byId(widget.levelId!);

  @override
  void initState() {
    super.initState();
    _showGrid = AppStore.instance.showGrid;
    // Hints bought or earned elsewhere land in the store; the badge follows.
    AppStore.instance.addListener(_onStoreChanged);
    _load();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppStore.instance.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _load() {
    _session = PlaySession(_level.clone());
    _hintId = null;
    _animatingId = null;
    _animPath = const [];
    _animArrow = null;
    _blockedId = null;
    _busy = false;
    _won = false;
    _gameOver = false;
    _hintsUsed = 0;
    _streak = _bestStreak = 0;
    Analytics.instance.track('level_start', _eventProps);
  }

  /// Which board an event is about.
  Map<String, Object?> get _eventProps => widget.isDaily
      ? const {'mode': 'daily'}
      : {'mode': 'campaign', 'level': _level.id};

  Future<void> _onTap(int arrowId) async {
    if (_busy || _won || _gameOver) return;
    final preview = _session.controller.preview(arrowId);
    if (preview.result == MoveResult.invalid) return;

    if (preview.result == MoveResult.blocked) {
      SoundService.instance.play(Sfx.blocked);
      SoundService.instance.hapticHeavy();
      _session.tap(arrowId);
      setState(() {
        _streak = 0;
        _blockedId = arrowId;
        _blockedNonce++;
      });
      Future.delayed(const Duration(milliseconds: 460), () {
        if (!mounted) return;
        setState(() => _blockedId = null);
        if (_session.isOutOfLives && !_gameOver) {
          _gameOver = true;
          Analytics.instance.track('level_fail', {
            ..._eventProps,
            'cleared': _session.cleared,
            'total': _session.totalArrows,
          });
          _showGameOver();
        }
      });
      return;
    }

    final arrow = _session.controller.arrows[arrowId]!.copy();
    if (_sinceClear.elapsed > _streakPause) _streak = 0;
    _sinceClear
      ..reset()
      ..start();
    setState(() {
      _streak++;
      _bestStreak = math.max(_bestStreak, _streak);
      _busy = true;
      _hintId = null;
      _animatingId = arrowId;
      _animPath = preview.path;
      _animArrow = arrow;
    });

    _session.tap(arrowId);
    SoundService.instance.playPop(_streak);
    SoundService.instance.hapticSelection();
  }

  Future<void> _onAnimComplete() async {
    setState(() {
      _animatingId = null;
      _animPath = const [];
      _animArrow = null;
      _busy = false;
    });

    if (_session.controller.isWon) {
      _won = true;
      final stars = _calcStars();
      SoundService.instance.play(Sfx.win);
      SoundService.instance.hapticMedium();
      final navigator = Navigator.of(context);
      var coins = 0;
      if (widget.isDaily) {
        coins = await AppStore.instance.recordDaily(stars, date: _day);
        // Tonight's reminder has nothing left to remind of.
        unawaited(ReminderService.instance.plan());
      } else if (widget.levelId != null) {
        coins = await AppStore.instance.completeLevel(
          widget.levelId!,
          stars: stars,
        );
      }
      await AppStore.instance.recordPlay(
        PlayResult(
          stars: stars,
          pieces: _session.totalArrows,
          bestStreak: _bestStreak,
          hints: _hintsUsed,
          isDaily: widget.isDaily,
        ),
      );
      await LeaderboardService.instance.submitScore();
      Analytics.instance.track(widget.isDaily ? 'daily_win' : 'level_win', {
        ..._eventProps,
        'stars': stars,
        'mistakes': _session.mistakes,
        'hints': _hintsUsed,
      });
      if (!mounted) return;
      final asked = await maybeAskForRating(stars: stars);
      if (!mounted) return;
      await _showWin(stars, coins);
      await afterWin(navigator, askedForRating: asked, daily: widget.isDaily);
    } else {
      setState(() {});
    }
  }

  /// One star per heart still beating.
  int _calcStars() => _session.lives.clamp(1, PlaySession.maxLives);

  Future<void> _showWin(int stars, int coins) async {
    final l = AppLocalizations.of(context);
    final hasNext = !widget.isDaily &&
        widget.levelId != null &&
        widget.levelId! < LevelCatalog.count;
    await showGamePanel(
      context,
      WinPanel(
        title: widget.isDaily ? l.gameDailyClear : l.gameCleared,
        subtitle: widget.isDaily
            ? l.dailyStreakDays(AppStore.instance.dailyStreak)
            : _level.label ?? l.gameLevelLabel(widget.levelId ?? 0),
        mistakes: _session.mistakes,
        hints: _hintsUsed,
        stars: stars,
        coins: coins,
        hasNext: hasNext,
        onShare: widget.isDaily
            ? () => ShareService.daily(context, date: _day, stars: stars)
            : null,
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
                builder: (_) => GameScreen(levelId: widget.levelId! + 1),
              ),
            );
          } else {
            Navigator.pop(context);
          }
        },
      ),
      behind: Confetti(
        colors: [
          AppColors.arrowLine,
          AppColors.arrowAccent,
          AppColors.accent,
          AppColors.success,
        ],
      ),
    );
  }

  Future<void> _showGameOver() async {
    final l = AppLocalizations.of(context);
    SoundService.instance.play(Sfx.blocked);
    await showGamePanel(
      context,
      OutOfHeartsPanel(
        cleared: _session.cleared,
        total: _session.totalArrows,
        onExtraHeart: () async {
          final earned = await AdsService.instance.showRewardedForExtraLife();
          Analytics.instance.track('extra_life', {
            ..._eventProps,
            'earned': earned ? 'yes' : 'no',
          });
          if (!mounted) return;
          if (!earned) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l.gameNoAdReady)),
            );
            return;
          }
          Navigator.pop(context);
          setState(() {
            _session.grantLife();
            _gameOver = false;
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

  /// The first hint on every board is free. After that a hint comes from
  /// the bonus stock — earned from ads or bought — and when that is empty the
  /// player is offered both ways to refill it.
  Future<void> _hint() async {
    final ids = _session.controller.clearableArrowIds();
    if (ids.isEmpty) return;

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
      _hintId = ids.first;
      _hintsUsed++;
    });
  }

  /// Restarting throws away a board in progress, so ask first once the player
  /// has actually made moves.
  Future<void> _confirmRestart() async {
    SoundService.instance.hapticSelection();
    if (_session.moves == 0 && _session.mistakes == 0) {
      setState(_load);
      return;
    }
    if (await confirmRestart(context) && mounted) {
      SoundService.instance.hapticMedium();
      setState(_load);
    }
  }

  void _toggleGrid() {
    SoundService.instance.hapticSelection();
    setState(() => _showGrid = !_showGrid);
    AppStore.instance.setShowGrid(_showGrid);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final level = _level;
    final title = widget.isDaily ? l.navDaily : level.difficulty;
    final subtitle = widget.isDaily ? l.gameToday : l.gameLevelNumber(level.id);

    return PopScope(
      // A board in progress lives only in memory, so leaving throws away
      // however far in the player was. Restarting already asks; Android's back
      // gesture is far easier to hit by accident than either button, so it has
      // to ask too. An untouched board leaves without comment.
      canPop: _won || (_session.moves == 0 && _session.mistakes == 0),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await confirmLeave(context)) navigator.pop();
      },
      child: Scaffold(
        body: BoardBackground(
          child: SafeArea(
            child: Column(
              children: [
                GameHeader(
                  title: title,
                  subtitle: subtitle,
                  lives: _session.lives,
                  left: [
                    CircleIconButton(
                      icon: Icons.play_arrow_rounded,
                      flipped: true,
                      tooltip: l.tooltipBack,
                      onTap: () => Navigator.pop(context),
                    ),
                    CircleIconButton(
                      icon: Icons.undo_rounded,
                      tooltip: l.gameTooltipUndo,
                      onTap: _busy || !_session.canUndo
                          ? null
                          : () {
                              if (_session.undo()) {
                                SoundService.instance.hapticSelection();
                                setState(() {
                                  _hintId = null;
                                  _streak = 0;
                                  _won = false;
                                });
                              }
                            },
                    ),
                  ],
                  right: CircleIconButton(
                    icon: Icons.cleaning_services_rounded,
                    tooltip: l.gameTooltipRestart,
                    onTap: _busy ? null : _confirmRestart,
                  ),
                ),
                BoardProgress(
                  cleared: _session.cleared,
                  total: _session.totalArrows,
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final board = placeBoard(constraints.biggest);
                      return Stack(
                        children: [
                          Positioned(
                            left: _boardGutter,
                            right: _boardGutter,
                            top: board.top,
                            height: board.side,
                            child: Center(
                              child: SizedBox.square(
                                dimension: board.side,
                                child: GameBoard(
                                  session: _session,
                                  onTap: _onTap,
                                  showGrid: _showGrid,
                                  hintId: _hintId,
                                  animatingId: _animatingId,
                                  animArrow: _animArrow,
                                  animPath: _animPath,
                                  blockedId: _blockedId,
                                  blockedNonce: _blockedNonce,
                                  onAnimComplete: _onAnimComplete,
                                ),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.topCenter,
                            child: ComboBadge(
                              count: _streak,
                              color: AppColors.accent,
                            ),
                          ),
                          Positioned(
                            right: 16,
                            bottom: 16,
                            child: Column(
                              children: [
                                HintButton(
                                  ready: (_hintsUsed == 0 ? 1 : 0) +
                                      AppStore.instance.bonusHints,
                                  tooltip: l.gameTooltipHint,
                                  onTap: _busy ? null : _hint,
                                ),
                                const SizedBox(height: 12),
                                CircleIconButton(
                                  icon: Icons.grid_on_rounded,
                                  active: _showGrid,
                                  tooltip: _showGrid
                                      ? l.gameTooltipHideGrid
                                      : l.gameTooltipShowGrid,
                                  onTap: _toggleGrid,
                                ),
                              ],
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
  }
}
