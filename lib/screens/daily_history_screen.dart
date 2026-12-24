import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../audio/sfx.dart';
import '../data/progress_store.dart';
import '../logic/daily_challenge.dart';
import '../logic/rewards.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_chrome.dart';
import '../widgets/arrow_glyph.dart';
import '../widgets/coin.dart';
import '../widgets/reward_panels.dart';
import 'game_screen.dart';

/// The daily board: the streak, today's button, and a calendar of every day
/// that was cleared.
class DailyHistoryScreen extends StatefulWidget {
  const DailyHistoryScreen({super.key});

  @override
  State<DailyHistoryScreen> createState() => _DailyHistoryScreenState();
}

class _DailyHistoryScreenState extends State<DailyHistoryScreen> {
  /// Months back from this one.
  int _back = 0;

  @override
  Widget build(BuildContext context) {
    // Streak and calendar change as soon as today's board is cleared.
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) => _build(context),
    );
  }

  void _play() {
    SoundService.instance.play(Sfx.tap);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          customLevel: DailyChallenge.levelForToday(),
          isDaily: true,
        ),
      ),
    );
  }

  Widget _build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = AppStore.instance;
    final today = store.dailyBestStars;
    final lost = store.lostStreak;
    return Scaffold(
      body: AtmosphereBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              AppHeader(
                title: l.dailyTitle,
                trailing: today == null
                    ? null
                    : Builder(
                        builder: (context) => CircleIconButton(
                          icon: Icons.ios_share_rounded,
                          tooltip: l.share,
                          onTap: () => ShareService.daily(
                            context,
                            date: dayKey(store.clock()),
                            stars: today,
                          ),
                        ),
                      ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    10,
                    20,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    _StreakCard(today: today, onPlay: _play),
                    if (lost > 0) ...[
                      const SizedBox(height: 12),
                      _SaveCard(lost: lost),
                    ],
                    const SizedBox(height: 12),
                    _month(l),
                    if (store.dailyHistory.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          l.dailyEmpty,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.muted, height: 1.4),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _month(AppLocalizations l) {
    final store = AppStore.instance;
    final now = store.clock();
    final first = DateTime(now.year, now.month - _back);
    final days = DateTime(first.year, first.month + 1, 0).day;
    // Weeks start on the day they start on where the player lives.
    final weekStart = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final lead = (first.weekday % 7 - weekStart + 7) % 7;
    final stars = {for (final r in store.dailyHistory) r.date: r.stars};
    final saved = store.savedDays;
    final oldest =
        store.dailyHistory.isEmpty ? null : store.dailyHistory.last.date;
    final hasOlder = oldest != null && oldest.compareTo(dayKey(first)) < 0;
    final letter = DateFormat('EEEEE', l.localeName);

    return GlowCard(
      tint: AppColors.accent,
      strength: 0.35,
      child: Column(
        children: [
          Row(
            children: [
              CircleIconButton(
                icon: Icons.chevron_left_rounded,
                size: 36,
                onTap: hasOlder ? () => setState(() => _back++) : null,
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM(l.localeName).format(first),
                  textAlign: TextAlign.center,
                  style: boldText(16, AppColors.ink),
                ),
              ),
              CircleIconButton(
                icon: Icons.chevron_right_rounded,
                size: 36,
                onTap: _back > 0 ? () => setState(() => _back--) : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    // The first of January 2023 was a Sunday.
                    letter.format(DateTime(2023, 1, 1 + (weekStart + i) % 7)),
                    textAlign: TextAlign.center,
                    style: boldText(11, AppColors.muted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var cell = 0; cell < lead + days; cell += 7)
            Row(
              children: [
                for (var i = cell; i < cell + 7; i++)
                  Expanded(
                    child: i < lead || i >= lead + days
                        ? const SizedBox.shrink()
                        : () {
                            final day = DateTime(
                              first.year,
                              first.month,
                              i - lead + 1,
                            );
                            final key = dayKey(day);
                            return _Day(
                              day: day.day,
                              stars: stars[key] ?? 0,
                              saved: saved.contains(key),
                              isToday: key == dayKey(now),
                              ahead: day.isAfter(now),
                            );
                          }(),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.today, required this.onPlay});

  final int? today;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = AppStore.instance;
    final streak = store.dailyStreak;
    return GlowCard(
      tint: flame,
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                size: 74,
                color: streak > 0 ? flame : AppColors.muted,
                shadows: [
                  if (streak > 0)
                    Shadow(color: flame.withValues(alpha: 0.6), blurRadius: 26),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l.dailyStreakDays(streak),
                        style: boldText(25, AppColors.ink),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l.streakBest(store.bestStreak),
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      today == null ? l.streakToday : l.homeDailyDone,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: today == null ? flame : AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: today == null
                ? Shine(
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onPlay,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            children: [
                              Text(l.dailyPlayToday),
                              const SizedBox(width: 12),
                              // What a perfect board would pay today.
                              PrizeRow(
                                Prize(
                                  coins: Rewards.forDaily(
                                    stars: 3,
                                    streak: streak + 1,
                                  ),
                                ),
                                size: 19,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                : OutlinedButton(
                    onPressed: onPlay,
                    style: quietButton(),
                    child: Text(l.gameReplay),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SaveCard extends StatelessWidget {
  const _SaveCard({required this.lost});

  final int lost;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Pressable(
      onTap: () => offerSaveStreak(context),
      child: GlowCard(
        tint: AppColors.danger,
        strength: 0.8,
        child: Row(
          children: [
            Icon(Icons.healing_rounded, color: AppColors.danger, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.streakSaveTitle(lost),
                    style: boldText(15, AppColors.ink),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    l.streakSaveBody,
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

/// One day of the calendar: lit and starred if it was cleared.
class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.stars,
    required this.saved,
    required this.isToday,
    required this.ahead,
  });

  final int day;
  final int stars;
  final bool saved;
  final bool isToday;
  final bool ahead;

  @override
  Widget build(BuildContext context) {
    final done = stars > 0;
    return Container(
      height: 44,
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: done
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFA45C), Color(0xFFE8661B)],
              )
            : null,
        color: done
            ? null
            : saved
                ? flame.withValues(alpha: 0.25)
                : ahead
                    ? Colors.transparent
                    : AppColors.ink.withValues(alpha: 0.05),
        border: isToday && !done ? Border.all(color: flame, width: 1.6) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$day',
            style: boldText(
              14,
              done
                  ? Colors.white
                  : isToday || saved
                      ? AppColors.ink
                      : AppColors.muted.withValues(alpha: ahead ? 0.45 : 0.9),
            ),
          ),
          if (done)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Icon(
                    Icons.star_rounded,
                    size: 10,
                    color: i < stars
                        ? const Color(0xFFFFF0B8)
                        : Colors.black.withValues(alpha: 0.28),
                  ),
              ],
            )
          else if (saved)
            const Icon(Icons.healing_rounded, size: 10, color: flame),
        ],
      ),
    );
  }
}
