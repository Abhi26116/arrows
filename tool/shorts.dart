// Records one clip for YouTube Shorts / Instagram Reels: 1080x1920, a phone
// under a caption, a level played to the very end. tool/shorts.sh is what you
// actually run; to add a clip, add it to [_clips].
//
// Nothing here is faked: it drives the screens the app ships, taps pieces the
// game reports as free and films whatever the widget tree draws. Only the
// caption, the frame and the rings that show the taps are laid over it, and
// the camera starts up close. Big flat boards play back at up to twice the
// speed.
//
// A clip has about a second before a thumb moves on, so something happens at
// once: a wrong tap that costs a heart, or pieces already flying.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:arrows_game/data/progress_store.dart';
import 'package:arrows_game/logic/block_catalog.dart';
import 'package:arrows_game/logic/level_generator.dart';
import 'package:arrows_game/screens/block_game_screen.dart';
import 'package:arrows_game/screens/game_screen.dart';
import 'package:arrows_game/theme/game_themes.dart';
import 'package:arrows_game/theme/theme_controller.dart';
import 'package:arrows_game/widgets/block_board.dart';
import 'package:arrows_game/widgets/game_board.dart';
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
    required this.sound,
    this.end = 'Arrows: Tap Escape Puzzle\nFree on Google Play',
  });

  /// There from the very first frame.
  final String caption;

  /// Takes the caption's place once the board is clear, beside the icon.
  final String end;

  /// The colour of the light behind the phone.
  final Color hue;
  final Future<void> Function(Film) play;

  /// The sound style it is played with. One that is free or earned with coins.
  final String sound;
}

final _clips = <String, _Clip>{
  'cube_satisfying': _Clip(
    caption: '69 blocks.\nNot one wrong tap.',
    hue: const Color(0xFF22B8E6),
    play: (film) => _blocks(film, 10, rush: 14),
    sound: 'marimba',
  ),
  'cube_challenge': _Clip(
    caption: 'Looks easy.',
    hue: const Color(0xFFB06BFF),
    play: (film) => _blocks(
      film,
      5,
      wrong: const ['Wrong.\n2 hearts left.', 'Wrong again.'],
      then: '1 heart left.\nNo more mistakes.',
      move: 11,
      turnAfter: 7,
    ),
    sound: 'bubbles',
  ),
  'challenge_level30': _Clip(
    caption: '30 arrows.\nOnly 8 can move.',
    // Not the red of its arrows: that much red looks like an alarm.
    hue: const Color(0xFF3F7DFF),
    play: (film) => _arrows(
      film,
      30,
      theme: 'midnight',
      wrong: const ['Not that one.'],
      then: 'One heart gone.\nNo more mistakes.',
    ),
    sound: 'marimba',
  ),
  'hindi_level56': _Clip(
    caption: 'आसान लगता है?',
    end: 'Arrows: तीर पहेली\nGoogle Play पर मुफ़्त',
    hue: GameThemes.candy.arrowLine,
    play: (film) => _arrows(
      film,
      56,
      theme: 'candy',
      wrong: const ['गलत!\n2 दिल बचे हैं।', 'फिर गलत!'],
      then: 'सिर्फ़ 1 दिल बचा है।\nअब हर तीर सही चाहिए।',
    ),
    sound: 'musicbox',
  ),
  'satisfying_level200': _Clip(
    caption: '110 arrows.\nNot one wrong tap.',
    hue: GameThemes.ocean.arrowLine,
    play: (film) => _arrows(film, 200, theme: 'ocean'),
    sound: 'bubbles',
  ),
  'level600': _Clip(
    caption: 'Level 600.\nThe last board.',
    hue: GameThemes.ember.arrowLine,
    play: (film) => _arrows(
      film,
      600,
      theme: 'ember',
      wrong: const ['Wrong.\n2 hearts left.', 'Wrong again.'],
      then: 'The last board.\n1 heart left.',
    ),
    sound: 'arcade',
  ),
};

/// How long a wrong tap has before the next thing happens.
const _oops = 17;

/// Plays a 3D level. First come the [wrong] taps, one for each of these
/// captions, and then the caption is [then]. With a [rush] instead, the first
/// blocks go twice as fast and the clip opens with one in the air.
Future<void> _blocks(
  Film film,
  int level, {
  List<String> wrong = const [],
  String? then,
  int rush = 0,
  int move = 9,
  int turnAfter = 14,
}) async {
  await film.tester.runAsync(() => BlockCatalog.prepare(level));
  // The shape has come together before the clip begins.
  await film.open(BlockGameScreen(levelId: level), skip: 60);
  await film.closeUp(find.byType(BlockBoard));
  if (wrong.isNotEmpty) await film.roll(6);
  for (final words in wrong) {
    film.cut(words);
    await film.tapWrongBlock(_oops);
  }
  if (then != null) film.cut(then);
  await film.solveBlocks(
    move: move,
    turnAfter: turnAfter,
    rush: rush,
    close: rush > 0 ? rush - 3 : 4,
  );
}

/// Plays a flat board, with the same [wrong] taps first. The game takes no tap
/// while an arrow is flying, so every move gets the same time in the game
/// whatever the pace; on a big board fewer frames are filmed across it, which
/// keeps the playing to about 22 seconds however many arrows there are.
Future<void> _arrows(
  Film film,
  int level, {
  required String theme,
  List<String> wrong = const [],
  String? then,
}) async {
  await AppStore.instance.buyTheme(theme, 0);
  await ThemeController.instance.setTheme(theme);
  final board = LevelCatalog.byId(level);
  await film.open(GameScreen(customLevel: board), skip: 20);
  await film.closeUp(find.byType(GameBoard));
  if (wrong.isNotEmpty) await film.roll(6);
  for (final words in wrong) {
    film.cut(words);
    await film.tapWrongArrow(_oops);
  }
  if (then != null) film.cut(then);
  await film.tapArrows(
    null,
    frames: (660 ~/ board.arrows.length).clamp(6, filmMove),
    close: wrong.isEmpty ? 8 : 5,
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
    final store = AppStore.instance;
    await store.buySound(clip.sound, 0);
    await store.setSoundStyleId(clip.sound);
    await store.setSoundEnabled(true);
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
    overhearSounds(film.hear);
    film.cut(clip.caption);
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

  /// The strip for the caption.
  static const _header = 150.0;

  /// How large the phone is up close: wider than the picture.
  static const _close = 1.5;

  /// Where what the camera is close to stands, below the caption.
  static const _middle = 340.0;

  /// The view of the phone: up close, all of it, or on the way back.
  Widget _camera(Widget device) => ValueListenableBuilder<FilmOverlay>(
    valueListenable: overlay,
    child: Align(alignment: Alignment.topCenter, child: device),
    builder: (context, now, child) {
      final near = Curves.easeInOut.transform(now.near);
      final from = (now.focus ?? Offset.zero) - const Offset(0, _header);
      final to = Offset.lerp(from, Offset(_size.width / 2, _middle), near)!;
      final scale = 1 + (_close - 1) * near;
      return Transform(
        transform: Matrix4.translationValues(to.dx, to.dy, 0)
          ..scaleByDouble(scale, scale, 1, 1)
          ..translateByDouble(-from.dx, -from.dy, 0, 1),
        child: child,
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Material(
      child: Stack(
        fit: StackFit.expand,
        children: [
          RawImage(image: backdrop),
          Positioned.fill(
            top: _header,
            child: ClipRect(child: _camera(_device(media))),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: _header,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 12),
                child: _words(),
              ),
            ),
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
          fontSize: last
              ? 27
              : text.contains('\n')
              ? 40
              : 56,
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
