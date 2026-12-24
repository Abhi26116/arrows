// Renders the App Store "Header and Search Results" creative asset:
//
//   flutter test tool/store_header.dart --update-goldens
//
// Output lands in store/header/.
//
// App Store Connect states the supported sizes on the version page itself:
// a header asset takes 5244x2950 or 3840x1646, and a search results asset
// takes 5244x2950, 3840x2560 or 1920x1280. 5244x2950 is therefore the one
// size that serves both, which is what Apple calls a universal asset.
//
// Apple's own guidance for this slot is to focus on a single clear idea, to
// keep the focal artwork centred so nothing important is clipped when the
// store crops it, and to let a short phrase enhance the picture rather than
// describe it. The safe area here is the 3840x1646 header crop centred in
// the 5244x2950 frame — the narrowest shape this image can be asked to
// become — which is 73% of the width and 56% of the height.
import 'dart:math';

import 'package:arrows_game/data/progress_store.dart';
import 'package:arrows_game/logic/block_catalog.dart';
import 'package:arrows_game/logic/block_puzzle.dart';
import 'package:arrows_game/logic/game_controller.dart';
import 'package:arrows_game/logic/level_generator.dart';
import 'package:arrows_game/theme/block_worlds.dart';
import 'package:arrows_game/theme/theme_controller.dart';
import 'package:arrows_game/widgets/block_board.dart';
import 'package:arrows_game/widgets/game_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'store_fonts.dart';
import 'store_play.dart';

const _size = Size(5244, 2950);
const _dpr = 2.0;

/// The flat game, faint behind the cube. Sixteen by nine, so that it fills the
/// frame, with short arrows and a high fill: at this scale a long arrow is a
/// bare line with its head somewhere off in the distance.
final _board = LevelGenerator(Random(5)).generate(
  id: 1000,
  rows: 9,
  cols: 16,
  fill: 0.62,
  maxLength: 6,
  bendChance: 0.50,
  maxBends: 2,
  captiveCount: 0,
  difficulty: 'Medium',
  label: 'Header',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({'theme_id': 'midnight'});
    await AppStore.instance.init();
    await ThemeController.instance.load();
    await loadStoreFonts();
  });

  testWidgets('header', (tester) async {
    tester.view.physicalSize = _size;
    tester.view.devicePixelRatio = _dpr;
    addTearDown(tester.view.reset);

    final cube = BlockSession(BlockCatalog.byId(10));
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: _size / _dpr),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: _Header(cube),
        ),
      ),
    );
    // A few blocks gone, and one caught on its way up.
    await playBlocks(tester, 9);

    await expectLater(
      find.byType(_Header),
      matchesGoldenFile('../store/header/header_universal.png'),
    );
    await tester.pumpWidget(const SizedBox());
  });
}

class _Header extends StatelessWidget {
  _Header(this.cube);

  final BlockSession cube;
  final _look = ValueNotifier(Offset.zero);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        return DecoratedBox(
          // The colours of the icon, so that the two belong together.
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0E8FD0), Color(0xFF1D3FBF), Color(0xFF2A0F78)],
              stops: [0, 0.5, 1],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Gone in the middle, where the words and the cube are.
              Opacity(
                opacity: 0.17,
                child: ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (rect) => const RadialGradient(
                    radius: 0.5,
                    colors: [
                      Color(0x00FFFFFF),
                      Color(0x00FFFFFF),
                      Colors.white,
                    ],
                    stops: [0, 0.62, 1],
                    transform: _Flat(1.9),
                  ).createShader(rect),
                  child: GameBoard(session: PlaySession(_board), onTap: (_) {}),
                ),
              ),
              // The light the cube stands in.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.36, -0.05),
                    radius: 0.72,
                    colors: [
                      Color(0xCC8FEBFF),
                      Color(0x665BB8FF),
                      Color(0x005BB8FF),
                    ],
                    stops: [0, 0.45, 1],
                  ),
                ),
              ),
              // Apple crops this image to shapes as narrow as 3840x1646.
              // Everything that matters stays inside that rectangle: 13.5% in
              // from the sides, 22% from the top and bottom.
              Positioned(
                left: w * 0.532,
                top: h * 0.486 - w * 0.16,
                width: w * 0.32,
                height: w * 0.32,
                child: FittedBox(
                  child: SizedBox.square(
                    dimension: 480,
                    child: BlockBoard(
                      session: cube,
                      world: BlockWorld.of(1),
                      look: _look,
                      onTapBlock: cube.tap,
                      onSettled: () {},
                    ),
                  ),
                ),
              ),
              Positioned(
                left: w * 0.157,
                width: w * 0.345,
                top: 0,
                bottom: 0,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _line('ARROWS', FontWeight.w800, 0.03, w * 0.345),
                    SizedBox(height: h * 0.012),
                    _line('Take the cube apart', FontWeight.w600, 0, w * 0.338),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _line(String text, FontWeight weight, double spacing, double width) =>
      SizedBox(
        width: width,
        child: FittedBox(
          fit: BoxFit.fitWidth,
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'DMSans',
              fontVariations: [FontVariation('wght', weight.value.toDouble())],
              fontWeight: weight,
              fontSize: 100,
              height: 1.05,
              letterSpacing: 100 * spacing,
              color: Colors.white,
              shadows: const [
                Shadow(
                  color: Color(0x66081050),
                  blurRadius: 22,
                  offset: Offset(0, 5),
                ),
              ],
            ),
          ),
        ),
      );
}

/// Stretches a round gradient sideways.
class _Flat extends GradientTransform {
  const _Flat(this.by);

  final double by;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.center.dx, 0, 0)
        ..multiply(Matrix4.diagonal3Values(by, 1, 1))
        ..multiply(Matrix4.translationValues(-bounds.center.dx, 0, 0));
}
