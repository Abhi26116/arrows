import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import '../models/direction.dart';
import '../services/ads_service.dart';
import '../widgets/arrow_glyph.dart';
import '../widgets/logo_cube.dart';
import 'home_screen.dart';

/// The opener. The phone shows the cube of the icon while the app starts, and
/// this begins with that same cube in that same place: it bursts into its
/// blocks, comes back together, lands on its ring, and the name comes up.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

/// The moments of the opener, in milliseconds.
abstract final class _At {
  static const burst = 160.0;
  static const apart = 640.0;
  static const landing = 1220.0;
  static const name = 1260.0;
  static const line = 1680.0;
  static const shine = 1880.0;
  static const end = 2400.0;
}

/// How far [t] is on the way between two moments.
double _way(double t, double from, double to, [Curve curve = Curves.linear]) =>
    curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  final _stage = _Stage();
  bool _started = false, _calm = false, _landed = false, _leaving = false;

  /// Where in the opener we are.
  double get _t => _calm ? _At.end : _c.value * _At.end;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((status) {
      if (status == AnimationStatus.completed) _goHome();
    });
    _c.addListener(() {
      if (_landed || _calm || _t < _At.landing) return;
      _landed = true;
      SoundService.instance.hapticMedium();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Without the show for anyone who has asked the phone for less movement.
    _calm = MediaQuery.disableAnimationsOf(context);
    _c.duration = Duration(milliseconds: _calm ? 1100 : _At.end.round());
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    _stage.dispose();
    super.dispose();
  }

  void _goHome() {
    if (_leaving || !mounted) return;
    _leaving = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: 1.06, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: const HomeScreen(),
          ),
        ),
      ),
    );
    // Consent and the ads start only now: on a first launch the consent form
    // would come up in the middle of the opener. Not awaited, and any screen
    // needing a banner joins the same run.
    AdsService.instance.ensureInitialized();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final view = View.of(context);
    // A tablet lays the app out smaller and enlarges it. The launch image is
    // not enlarged, so the cube has to start that much smaller here.
    final shrink = size.width * view.devicePixelRatio / view.physicalSize.width;
    final unit = math.min(104.0, size.shortestSide * 0.27);
    final middle = Offset(size.width / 2, size.height * 0.40);
    return Scaffold(
      backgroundColor: _Stage.dark,
      body: GestureDetector(
        // Nobody should have to sit through it twice.
        onTap: _goHome,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _StagePainter(
                  _stage,
                  _c,
                  () => _t,
                  from: LogoCube.around(
                    size.center(Offset.zero),
                    LogoCube.launchUnit * shrink,
                  ),
                  to: LogoCube.around(middle, unit),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              top: middle.dy + unit * 1.72,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => _Name(_t),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The name, letter by letter, an arrow running out on either side of it, and
/// the line below.
class _Name extends StatelessWidget {
  const _Name(this.t);

  final double t;

  static const _name = 'ARROWS';

  @override
  Widget build(BuildContext context) {
    final out = _way(t, _At.line - 120, _At.line + 260, Curves.easeOutCubic);
    final shine = _way(t, _At.shine, _At.shine + 420);
    final line = _way(t, _At.line, _At.line + 300, Curves.easeOut);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _arrow(Direction.left, const Color(0xFFFF6E9A), out),
              const SizedBox(width: 14),
              Semantics(
                label: _name,
                excludeSemantics: true,
                child: ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (rect) => _paint(shine).createShader(rect),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < _name.length; i++) _letter(i),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 11),
              _arrow(Direction.right, const Color(0xFFFFB13D), out),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Opacity(
          opacity: line * 0.85,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - line)),
            child: Text(
              AppLocalizations.of(context).appTagline,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'DMSans',
                fontSize: 15,
                height: 1.35,
                color: Color(0xFFDCE8FF),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Pink to white to blue like the title on the home screen, with a light
  /// that runs across once.
  static LinearGradient _paint(double shine) {
    const colors = [Color(0xFFFF9DBB), Color(0xFFFFFFFF), Color(0xFF8FE4FF)];
    if (shine <= 0 || shine >= 1) return const LinearGradient(colors: colors);
    final at = -0.2 + 1.4 * shine;
    Color base(double x) => x < 0.5
        ? Color.lerp(colors[0], colors[1], x * 2)!
        : Color.lerp(colors[1], colors[2], x * 2 - 1)!;
    // The middle letters are white already, so the light has a dark edge.
    Color edge(double x) => Color.lerp(base(x), const Color(0xFF2B6BFF), 0.5)!;
    final stops = [
      for (final d in const [-0.18, -0.09, 0.0, 0.09, 0.18])
        (at + d).clamp(0.0, 1.0),
    ];
    return LinearGradient(
      colors: [
        colors[0],
        base(stops[0]),
        edge(stops[1]),
        const Color(0xFFFFFFFF),
        edge(stops[3]),
        base(stops[4]),
        colors[2],
      ],
      stops: [0, ...stops, 1],
    );
  }

  Widget _letter(int i) {
    final from = _At.name + i * 46;
    final up = _way(t, from, from + 360, Curves.easeOutBack);
    return Opacity(
      opacity: _way(t, from, from + 140),
      child: Transform.translate(
        offset: Offset(0, 34 * (1 - up)),
        child: Transform.scale(
          scale: 0.5 + 0.5 * up,
          child: Text(
            _name[i],
            textScaler: TextScaler.noScaling,
            style: const TextStyle(
              fontFamily: 'DMSans',
              fontVariations: [FontVariation('wght', 800)],
              fontWeight: FontWeight.w800,
              fontSize: 50,
              height: 1.1,
              letterSpacing: 3,
              color: Color(0xFFFFFFFF),
            ),
          ),
        ),
      ),
    );
  }

  Widget _arrow(Direction way, Color color, double out) => Opacity(
    opacity: out,
    child: Transform.translate(
      offset: Offset(-way.dCol * 46 * (1 - out), 0),
      child: ArrowGlyph(direction: way, color: color, size: 36, glow: true),
    ),
  );
}

/// One of the 26 blocks the cube is made of.
class _Block {
  _Block(this.i, this.j, this.k, math.Random random)
    : reach = 1.3 + 1.2 * random.nextDouble(),
      lift = (random.nextDouble() - 0.45) * 0.7,
      spin = (random.nextDouble() - 0.5) * math.pi * 2.4;

  /// Its place along x, y and z, each from 0 to 2.
  final int i, j, k;

  /// How far out it goes, how much it rises, and how far it turns.
  final double reach, lift, spin;
}

/// What stays the same from frame to frame.
class _Stage {
  static const dark = Color(0xFF0B1020);

  final math.Random _random = math.Random(7);

  late final blocks = [
    for (var i = 0; i < 3; i++)
      for (var j = 0; j < 3; j++)
        for (var k = 0; k < 3; k++)
          if (i != 1 || j != 1 || k != 1) _Block(i, j, k, _random),
  ];

  /// Across, down, size and phase.
  late final stars = [
    for (var n = 0; n < 54; n++)
      (
        _random.nextDouble(),
        _random.nextDouble(),
        0.6 + 1.5 * _random.nextDouble(),
        _random.nextDouble() * math.pi * 2,
      ),
  ];

  /// The arrows that run out when the cube lands: the way they go, when, and
  /// how long they are.
  late final runners = [
    for (var n = 0; n < 14; n++)
      (
        (n + 0.25 + 0.5 * _random.nextDouble()) * math.pi / 7,
        _random.nextDouble() * 170,
        0.5 + 0.5 * _random.nextDouble(),
        const [
          LogoCube.pink,
          Color(0xFFFFB13D),
          Color(0xFFA985FF),
          Color(0xFF7DE8FF),
        ][n % 4],
      ),
  ];

  /// Sparks off the ring: the way out, speed and size.
  late final sparks = [
    for (var n = 0; n < 40; n++)
      (
        _random.nextDouble() * math.pi * 2,
        0.5 + _random.nextDouble(),
        1.4 + 2.2 * _random.nextDouble(),
      ),
  ];

  /// The faces, drawn once and played back for every block.
  late final Map<LogoFace, ui.Picture> faces = {
    for (final face in LogoFace.values) face: _draw(face),
  };

  static ui.Picture _draw(LogoFace face) {
    final recorder = ui.PictureRecorder();
    face.paint(
      Canvas(recorder)..drawRect(
        const Rect.fromLTWH(-0.1, -0.1, 1.2, 1.2),
        Paint()..color = LogoCube.outline,
      ),
    );
    return recorder.endRecording();
  }

  void dispose() {
    for (final picture in faces.values) {
      picture.dispose();
    }
  }
}

class _StagePainter extends CustomPainter {
  _StagePainter(
    this.stage,
    Listenable clock,
    this.time, {
    required this.from,
    required this.to,
  }) : super(repaint: clock);

  final _Stage stage;
  final double Function() time;

  /// The cube of the launch image, and the one it becomes.
  final LogoCube from, to;

  static const _cyan = Color(0xFF7DE8FF);

  @override
  void paint(Canvas canvas, Size size) {
    final t = time();
    final move = _way(t, _At.burst, _At.landing, Curves.easeInOutCubic);
    final unit = ui.lerpDouble(from.unit, to.unit, move)!;
    final foot = Offset.lerp(from.foot, to.foot, move)!;
    final middle = foot - Offset(0, unit * LogoCube.height / 2);

    _light(canvas, size, t, middle);
    _stars(canvas, size, t);
    _runners(canvas, size, t, middle, unit);
    _ring(canvas, size, t, foot, unit);

    // It draws itself in before the burst, and gives a little on landing.
    final since = t - _At.landing;
    final squash = since <= 0
        ? 0.0
        : 0.16 * math.exp(-since / 110) * math.cos(since / 46);
    final breath = 1 - 0.09 * math.sin(math.pi * _way(t, 0, _At.burst + 40));
    canvas
      ..save()
      ..translate(foot.dx, foot.dy)
      ..scale(breath * (1 + squash), breath * (1 - squash))
      ..translate(-foot.dx, -foot.dy);
    _cube(canvas, t, middle, LogoCube(foot, unit));
    canvas.restore();

    _sparks(canvas, t, foot, unit);
  }

  void _light(Canvas canvas, Size size, double t, Offset middle) {
    final all = Offset.zero & size;
    canvas.drawRect(all, Paint()..color = _Stage.dark);
    final bloom = _way(t, 60, 760, Curves.easeOut);
    if (bloom <= 0) return;
    canvas.drawRect(
      all,
      Paint()
        ..shader = ui.Gradient.radial(
          middle,
          size.longestSide * (0.35 + 0.42 * bloom),
          [
            const Color(0xFF2A6BF2).withValues(alpha: bloom),
            const Color(0xFF2440B8).withValues(alpha: 0.92 * bloom),
            const Color(0xFF2C1377).withValues(alpha: 0.80 * bloom),
            const Color(0xFF0B1020).withValues(alpha: 0),
          ],
          const [0, 0.34, 0.68, 1],
        ),
    );

    final since = t - _At.landing;
    final rays = _way(t, _At.landing, _At.landing + 260);
    if (rays > 0) {
      final far = size.longestSide * 0.62;
      final path = Path();
      for (var n = 0; n < 12; n++) {
        final angle = n * math.pi / 6 + since * 0.00022;
        path
          ..moveTo(middle.dx, middle.dy)
          ..lineTo(
            middle.dx + far * math.cos(angle - 0.10),
            middle.dy + far * math.sin(angle - 0.10),
          )
          ..lineTo(
            middle.dx + far * math.cos(angle + 0.10),
            middle.dy + far * math.sin(angle + 0.10),
          )
          ..close();
      }
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.radial(middle, far, [
            _cyan.withValues(alpha: 0.22 * rays),
            _cyan.withValues(alpha: 0),
          ]),
      );
    }

    // The light behind the cube, and the flash when it lands.
    final flash = since < 0 ? 0.0 : math.exp(-since / 130);
    final glow = to.unit * (2.1 + 1.6 * flash);
    canvas.drawCircle(
      middle,
      glow,
      Paint()
        ..shader = ui.Gradient.radial(middle, glow, [
          const Color(0xFF9AF0FF).withValues(alpha: 0.50 * bloom + 0.45 * flash),
          const Color(0xFF9AF0FF).withValues(alpha: 0),
        ]),
    );
  }

  void _stars(Canvas canvas, Size size, double t) {
    final shown = _way(t, 100, 700);
    if (shown <= 0) return;
    final paint = Paint();
    for (final (x, y, r, phase) in stage.stars) {
      final twinkle = 0.55 + 0.45 * math.sin(phase + t / 260);
      paint.color = Color.fromRGBO(220, 235, 255, 0.55 * shown * twinkle);
      final up = (y - t * 0.000012 * (4 + r * 4)) % 1;
      canvas.drawCircle(Offset(x * size.width, up * size.height), r, paint);
    }
  }

  /// Neon arrows shoot out from behind the cube and off the screen.
  void _runners(Canvas canvas, Size size, double t, Offset middle, double unit) {
    for (final (angle, late, length, color) in stage.runners) {
      final from = _At.landing - 30 + late;
      final p = _way(t, from, from + 640);
      if (p <= 0 || p >= 1) continue;
      final way = Offset(math.cos(angle), math.sin(angle));
      final far = size.longestSide * 0.62;
      final tip = middle + way * (unit * 0.5 + far * p * (0.45 + 0.55 * p));
      final tail = tip - way * unit * (0.35 + 1.1 * p) * length;
      final alpha = (1 - _way(p, 0.7, 1)) * _way(p, 0, 0.08);
      final wide = unit * 0.075;
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final fade = ui.Gradient.linear(tail, tip, [
        color.withValues(alpha: 0),
        color.withValues(alpha: alpha),
      ]);
      canvas.drawLine(
        tail,
        tip,
        line
          ..shader = fade
          ..strokeWidth = wide,
      );
      final side = Offset(-way.dy, way.dx);
      final back = tip - way * unit * 0.17;
      canvas.drawPath(
        Path()
          ..moveTo(
            back.dx + side.dx * unit * 0.15,
            back.dy + side.dy * unit * 0.15,
          )
          ..lineTo(tip.dx, tip.dy)
          ..lineTo(
            back.dx - side.dx * unit * 0.15,
            back.dy - side.dy * unit * 0.15,
          ),
        line
          ..shader = null
          ..color = Color.lerp(
            color,
            const Color(0xFFFFFFFF),
            0.35,
          )!.withValues(alpha: alpha),
      );
    }
  }

  /// The ring the cube stands on, as in the icon, and the waves that run out
  /// from it.
  void _ring(Canvas canvas, Size size, double t, Offset foot, double unit) {
    final centre = foot - Offset(0, unit * 0.32);
    Rect oval(double by) => Rect.fromCenter(
      center: centre,
      width: unit * 2.2 * by,
      height: unit * 1.1 * by,
    );
    final line = Paint()..style = PaintingStyle.stroke;

    final shade = _way(t, _At.landing - 160, _At.landing);
    if (shade > 0) {
      final under = Rect.fromCenter(
        center: centre + Offset(0, unit * 0.09),
        width: unit * 2.0,
        height: unit * 0.92,
      );
      canvas
        ..save()
        ..translate(under.center.dx, under.center.dy)
        ..scale(1, under.height / under.width)
        ..drawCircle(
          Offset.zero,
          under.width / 2,
          Paint()
            ..shader = ui.Gradient.radial(
              Offset.zero,
              under.width / 2,
              [
                Color.fromRGBO(4, 4, 24, 0.75 * shade),
                const Color.fromRGBO(4, 4, 24, 0),
              ],
              const [0.45, 1],
            ),
        )
        ..restore();
    }

    for (final late in const [0.0, 130.0]) {
      final p = _way(
        t,
        _At.landing + late,
        _At.landing + late + 620,
        Curves.easeOutCubic,
      );
      if (p <= 0 || p >= 1) continue;
      canvas.drawOval(
        oval(1 + 3.2 * p),
        line
          ..strokeWidth = unit * 0.10 * (1 - p) + 1
          ..color = _cyan.withValues(alpha: 0.75 * (1 - p)),
      );
    }

    final round = _way(
      t,
      _At.landing - 60,
      _At.landing + 260,
      Curves.easeOutCubic,
    );
    if (round <= 0) return;
    void arc(double by, double width, double alpha) => canvas.drawArc(
      oval(by),
      math.pi / 2 - math.pi * round,
      2 * math.pi * round,
      false,
      line
        ..strokeWidth = unit * width
        ..color = _cyan.withValues(alpha: alpha),
    );
    arc(1, 0.17, 0.10);
    arc(1, 0.10, 0.16);
    arc(1, 0.034, 1);
    arc(0.86, 0.015, 0.45);
  }

  void _sparks(Canvas canvas, double t, Offset foot, double unit) {
    final since = (t - _At.landing) / 1000;
    if (since <= 0 || since > 0.95) return;
    final paint = Paint();
    for (final (angle, speed, r) in stage.sparks) {
      final out = unit * (0.9 + 2.6 * speed * since);
      final up = unit * (3.0 * speed * since - 4.2 * since * since);
      final fade = (1 - since / 0.95).clamp(0.0, 1.0);
      paint.color = Color.lerp(
        const Color(0xFFFFFFFF),
        _cyan,
        (since * 2).clamp(0.0, 1.0),
      )!.withValues(alpha: fade);
      canvas.drawCircle(
        foot +
            Offset(
              math.cos(angle) * out,
              math.sin(angle) * out * 0.5 - unit * 0.32 - up,
            ),
        r * (0.5 + 0.5 * fade),
        paint,
      );
    }
  }

  // —— The cube ——

  /// The four sides: the way each one faces along x and z, which way is right
  /// for someone who looks at it, and what is on it.
  static const _sides = [
    (-1.0, 0.0, 0.0, -1.0, LogoFace.pink),
    (0.0, -1.0, 1.0, 0.0, LogoFace.violet),
    (1.0, 0.0, 0.0, 1.0, LogoFace.pink),
    (0.0, 1.0, -1.0, 0.0, LogoFace.violet),
  ];

  void _cube(Canvas canvas, double t, Offset middle, LogoCube whole) {
    final out = t < _At.apart
        ? _way(t, _At.burst, _At.apart, Curves.easeOutCubic)
        : 1 - _way(t, _At.apart, _At.landing, Curves.easeInCubic);
    if (out <= 0) return whole.paint(canvas);

    // Once around in the time it is apart, so that it lands facing the way it
    // started.
    final turn =
        2 * math.pi * _way(t, _At.burst, _At.landing, Curves.easeInOutSine);
    final placed = [
      for (final block in stage.blocks) _place(block, out, turn),
    ]..sort((a, b) => a.near.compareTo(b.near));
    for (final p in placed) {
      _block(canvas, p, out, middle, whole.unit);
    }
  }

  static ({_Block block, double x, double y, double z, double turn, double near})
  _place(_Block block, double out, double turn) {
    final far = 1 + out * block.reach;
    final x = (block.i - 1) / 3 * far, z = (block.k - 1) / 3 * far;
    final y = (block.j - 1) / 3 * far + out * block.lift;
    final c = math.cos(turn), s = math.sin(turn);
    final atX = x * c - z * s, atZ = x * s + z * c;
    return (
      block: block,
      x: atX,
      y: y,
      z: atZ,
      turn: turn + out * block.spin,
      near: -(atX + atZ) * 0.57 + y * 0.6,
    );
  }

  /// Where a step along x, y and z goes on the canvas, as in [LogoCube.at].
  static Offset _flat(double x, double y, double z) => Offset(
    (x - z) * LogoCube.across,
    -(x + z) * LogoCube.slope - y * LogoCube.upright,
  );

  void _block(
    Canvas canvas,
    ({_Block block, double x, double y, double z, double turn, double near}) p,
    double out,
    Offset middle,
    double unit,
  ) {
    final block = p.block;
    // What comes towards the viewer grows.
    final size = unit * (1 + 0.42 * out * p.near).clamp(0.5, 1.8);
    final at = middle + _flat(p.x, p.y, p.z) * size;
    final c = math.cos(p.turn), s = math.sin(p.turn);
    Offset go(double x, double y, double z) =>
        _flat(x * c - z * s, y, x * s + z * c) * size;

    // From the middle of this block to the middle of the cube.
    final x0 = -(block.i - 1) / 3,
        y0 = -(block.j - 1) / 3,
        z0 = -(block.k - 1) / 3;
    final faces = <(LogoFace, bool, Rect, Offset, Offset, Offset)>[];
    void face(
      LogoFace face,
      bool outside,
      int across,
      int down,
      Offset corner,
      Offset u,
      Offset v,
    ) => faces.add((
      face,
      outside,
      Rect.fromLTWH(across / 3, down / 3, 1 / 3, 1 / 3),
      at + corner,
      u,
      v,
    ));

    for (final (nx, nz, ux, uz, art) in _sides) {
      // Turned away from the viewer.
      if ((nx * c - nz * s) + (nx * s + nz * c) >= -1e-3) continue;
      final deep = nx != 0 ? block.i : block.k;
      final along = ux != 0 ? block.i : block.k;
      final outside = deep == (nx + nz > 0 ? 2 : 0);
      // A side inside the cube sits on this block, not on the cube.
      final push = outside ? 0.5 : (nx + nz) * ((deep - 1) / 3) + 1 / 6;
      face(
        art,
        outside,
        ux + uz > 0 ? along : 2 - along,
        2 - block.j,
        go(
          x0 + nx * push - ux * 0.5,
          y0 + 0.5,
          z0 + nz * push - uz * 0.5,
        ),
        go(ux, 0, uz),
        go(0, -1, 0),
      );
    }
    final top = block.j == 2;
    face(
      LogoFace.amber,
      top,
      block.i,
      2 - block.k,
      go(x0 - 0.5, y0 + (top ? 0.5 : (block.j - 1) / 3 + 1 / 6), z0 + 0.5),
      go(1, 0, 0),
      go(0, 0, -1),
    );

    // A dark edge around all of it, then the faces.
    final edge = Path();
    for (final (_, _, cell, corner, u, v) in faces) {
      Offset on(Offset p) => corner + u * p.dx + v * p.dy;
      edge.addPolygon([
        on(cell.topLeft),
        on(cell.topRight),
        on(cell.bottomRight),
        on(cell.bottomLeft),
      ], true);
    }
    canvas.drawPath(
      edge,
      Paint()
        ..color = LogoCube.outline
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = size * 0.07,
    );
    for (final (art, outside, cell, corner, u, v) in faces) {
      canvas
        ..save()
        ..transform(LogoCube.bend(corner, u, v));
      if (outside) {
        canvas
          ..clipRect(cell)
          ..drawPicture(stage.faces[art]!);
      } else {
        canvas
          ..drawRect(
            cell,
            Paint()..color = Color.lerp(art.color, LogoCube.outline, 0.62)!,
          )
          ..drawRect(
            cell.deflate(0.035),
            Paint()..color = Color.lerp(art.color, LogoCube.outline, 0.38)!,
          );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_StagePainter old) =>
      old.from.unit != from.unit ||
      old.from.foot != from.foot ||
      old.to.unit != to.unit ||
      old.to.foot != to.foot;
}
