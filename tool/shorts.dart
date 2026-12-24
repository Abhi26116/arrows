// Records one clip for YouTube Shorts / Instagram Reels: 1080x1920, a phone
// under a caption, a level played to the very end. tool/shorts.sh is what you
// actually run; to add a clip, add it to [_clips].
//
// Nothing here is faked: it drives the screens the app ships, taps pieces the
// game reports as free and films whatever the widget tree draws. Only the
// caption, the frame and the rings that show the taps are laid over it. Big
// flat boards play back at up to twice the speed.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:arrows_game/data/progress_store.dart';
import 'package:arrows_game/logic/block_catalog.dart';
import 'package:arrows_game/logic/level_generator.dart';
import 'package:arrows_game/screens/block_game_screen.dart';
import 'package:arrows_game/screens/game_screen.dart';
import 'package:arrows_game/theme/game_themes.dart';
import 'package:arrows_game/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'store_film.dart';
import 'store_fonts.dart';
import 'store_play.dart';

const _name = String.fromEnvironment('CLIP');
const _out = String.fromEnvironment('OUT');

/// Devanagari for Hindi captions; DM Sans has no Indic glyphs.
const _devanagariFont = '/System/Library/Fonts/Kohinoor.ttc';

const _size = Size(540, 960);

class _Clip {
  const _Clip({
    required this.caption,
    required this.hue,
    required this.play,
    this.end = 'Arrows: Tap Escape Puzzle\nFree on the App Store',
  });

  final String caption;

  /// Takes the caption's place once the board is clear, beside the icon.
  final String end;

  /// The colour of the light behind the phone.
  final Color hue;
  final Future<void> Function(Film) play;
}

final _clips = <String, _Clip>{
  'cube_satisfying': _Clip(
    caption: 'Taking a cube apart,\none block at a time',
    hue: const Color(0xFF22B8E6),
    play: (film) => _blocks(film, 10),
  ),
  'cube_challenge': _Clip(
    caption: 'Pause.\nWhich block goes first?',
    hue: const Color(0xFFB06BFF),
    play: (film) => _blocks(film, 5, hold: 90, move: 13, turnAfter: 7),
  ),
  'challenge_level30': _Clip(
    caption: 'Pause. Which arrows\ncan escape first?',
    // Not the red of its arrows: that much red looks like an alarm.
    hue: const Color(0xFF3F7DFF),
    play: (film) => _arrows(film, 30, theme: 'midnight', hold: 90),
  ),
  'hindi_level56': _Clip(
    caption: 'क्या आप सारे तीर\nसही क्रम में निकाल सकते हैं?',
    end: 'Arrows: तीर पहेली\nApp Store पर मुफ़्त',
    hue: GameThemes.candy.arrowLine,
    play: (film) => _arrows(film, 56, theme: 'candy'),
  ),
  'satisfying_level200': _Clip(
    caption: 'Clearing an 18x18 board,\none arrow at a time',
    hue: GameThemes.ocean.arrowLine,
    play: (film) => _arrows(film, 200, theme: 'ocean'),
  ),
  'level600': _Clip(
    caption: 'Level 600.\nThe last board.',
    hue: GameThemes.ember.arrowLine,
    play: (film) => _arrows(film, 600, theme: 'ember'),
  ),
};

/// Plays a 3D level. [hold] is how long to leave it alone first, for a clip
/// that asks which one goes first.
Future<void> _blocks(
  Film film,
  int level, {
  int hold = 0,
  int move = 9,
  int turnAfter = 14,
}) async {
  await film.tester.runAsync(() => BlockCatalog.prepare(level));
  await film.open(BlockGameScreen(levelId: level), skip: 6);
  await film.roll(40 + hold);
  await film.solveBlocks(move: move, turnAfter: turnAfter);
}

/// Plays a flat board. The game takes no tap while an arrow is flying, so
/// every move gets the same time in the game whatever the pace; on a big board
/// fewer frames are filmed across it, which keeps the playing to about 26
/// seconds however many arrows there are.
Future<void> _arrows(
  Film film,
  int level, {
  required String theme,
  int hold = 0,
}) async {
  await AppStore.instance.buyTheme(theme, 0);
  await ThemeController.instance.setTheme(theme);
  final board = LevelCatalog.byId(level);
  await film.open(GameScreen(customLevel: board));
  await film.roll(20 + hold);
  await film.tapArrows(
    null,
    frames: (780 ~/ board.arrows.length).clamp(6, filmMove),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('record $_name', timeout: const Timeout(Duration(minutes: 10)), (
    tester,
  ) async {
    final clip = _clips[_name];
    if (clip == null) fail('CLIP must be one of ${_clips.keys.join(", ")}');
    if (_out.isEmpty) fail('Pass --dart-define=OUT=<file.mkv>');

    muteSounds();
    ignoreMissingPlugins();
    await loadStoreFonts();
    await (FontLoader('Devanagari')..addFont(
          Future.value(
            File(_devanagariFont).readAsBytesSync().buffer.asByteData(),
          ),
        ))
        .load();
    await loadStoreProgress();
    final icon = (await tester.runAsync(() async {
      final bytes = File('assets/icon/app_icon.png').readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 256);
      return (await codec.getNextFrame()).image;
    }))!;
    addTearDown(icon.dispose);
    final backdrop = (await tester.runAsync(() => _backdrop(clip.hue)))!;
    addTearDown(backdrop.dispose);

    final film = Film(
      tester,
      _size,
      2,
      _out,
      (app, overlay) => _Frame(
        clip: clip,
        icon: icon,
        backdrop: backdrop,
        overlay: overlay,
        child: app,
      ),
    );
    film.say(clip.caption);
    await clip.play(film);
    // The win, and a moment to read where to get it.
    await film.roll(12);
    film.say(null);
    await film.roll(9);
    film.say(clip.end);
    await film.roll(78);
    await film.finish();
  });
}

/// The light behind the phone and the phone's shadow. Drawn once: the wide
/// blur is slow, and filming has to keep up with the game's own clock.
Future<ui.Image> _backdrop(Color hue) {
  final hsl = HSLColor.fromColor(hue);
  Color shade(double lightness) => hsl
      .withSaturation((hsl.saturation * 1.2).clamp(0.0, 1.0))
      .withLightness(lightness)
      .toColor();
  final all = Offset.zero & _size;
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..scale(2)
    ..drawRect(
      all,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [shade(0.24), shade(0.11), shade(0.05)],
          stops: const [0, 0.5, 1],
        ).createShader(all),
    )
    ..drawRect(
      all,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.9, -0.95),
          radius: 0.85,
          colors: [hue.withValues(alpha: 0.42), hue.withValues(alpha: 0)],
        ).createShader(all),
    )
    ..drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(83, 164, 374, 796),
        const Radius.circular(40),
      ),
      Paint()
        ..color = const Color(0x80000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 17),
    );
  return recorder.endRecording().toImage(1080, 1920);
}

/// The caption, and the phone framed below it. The phone keeps its real size
/// and is scaled down as a whole, so the game lays out exactly as it does on
/// an iPhone. The board and the words sit clear of the bottom fifth and the
/// right edge, where YouTube and Instagram draw their own buttons and titles.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.clip,
    required this.icon,
    required this.backdrop,
    required this.overlay,
    required this.child,
  });

  final _Clip clip;
  final ui.Image icon;
  final ui.Image backdrop;
  final ValueNotifier<FilmOverlay> overlay;
  final Widget child;

  static const _phone = Size(443, 960);
  static const _phoneWidth = 362.0;
  static const _bezel = 6.0;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Material(
      child: Stack(
        fit: StackFit.expand,
        children: [
          RawImage(image: backdrop),
          Column(
            children: [
              SizedBox(
                height: 150,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 44, 24, 12),
                  child: _words(),
                ),
              ),
              _device(media),
            ],
          ),
          IgnorePointer(
            child: ValueListenableBuilder<FilmOverlay>(
              valueListenable: overlay,
              builder: (context, now, _) =>
                  CustomPaint(painter: TouchPainter(now, 0.85)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _device(MediaQueryData media) => Container(
    width: _phoneWidth + _bezel * 2,
    height: _phoneWidth * _phone.height / _phone.width + _bezel * 2,
    padding: const EdgeInsets.all(_bezel),
    decoration: BoxDecoration(
      color: const Color(0xFF2C303C),
      borderRadius: BorderRadius.circular(40),
      border: Border.all(color: const Color(0xFF4A5060), width: 1.2),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: FittedBox(
        child: SizedBox.fromSize(
          size: _phone,
          child: MediaQuery(
            data: media.copyWith(
              size: _phone,
              padding: EdgeInsets.zero,
              viewPadding: EdgeInsets.zero,
            ),
            child: child,
          ),
        ),
      ),
    ),
  );

  Widget _words() => ValueListenableBuilder<FilmOverlay>(
    valueListenable: overlay,
    builder: (context, now, _) {
      final text = now.text ?? '';
      final last = text == clip.end;
      final words = Text(
        text,
        textAlign: last ? TextAlign.left : TextAlign.center,
        style: TextStyle(
          fontFamily: 'DMSans',
          fontFamilyFallback: const ['Devanagari'],
          fontVariations: const [FontVariation('wght', 800)],
          fontWeight: FontWeight.w800,
          fontSize: last ? 27 : 34,
          height: 1.16,
          letterSpacing: -0.6,
          color: Colors.white,
          shadows: const [
            Shadow(
              color: Color(0x8C000000),
              blurRadius: 14,
              offset: Offset(0, 2),
            ),
          ],
        ),
      );
      return Opacity(
        opacity: Curves.easeOut.transform(now.shown),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: last
              ? Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(17),
                      child: RawImage(image: icon, width: 76, height: 76),
                    ),
                    const SizedBox(width: 16),
                    words,
                  ],
                )
              : words,
        ),
      );
    },
  );
}
