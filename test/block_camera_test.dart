import 'dart:math';

import 'package:arrows_game/logic/block_catalog.dart';
import 'package:arrows_game/models/block_arrow.dart';
import 'package:arrows_game/widgets/block_camera.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = Size(380, 420);

BlockCamera _camera(int level, double yaw, double pitch) =>
    BlockCamera.fit(BlockCatalog.byId(level), _size, yaw: yaw, pitch: pitch);

Set<Cell3> _cells(int level) => {
  for (final b in BlockCatalog.byId(level).blocks) ...b.cells,
};

/// Every pair must come out in an order that hides the right one.
void _expectOrdered(List<LatticeCube> out, Vec3 eye, String reason) {
  for (var i = 0; i < out.length; i++) {
    for (var j = i + 1; j < out.length; j++) {
      expect(
        drawsBefore(out[j], out[i], eye),
        isFalse,
        reason: '$reason: ${out[j].position} drawn over ${out[i].position}',
      );
    }
  }
}

void main() {
  test('dragging right turns the front to the right, down shows the top', () {
    final flat = _camera(4, 0, 0);
    expect(flat.turn((0, 0, 1)).$3, closeTo(1, 1e-9));
    expect(_camera(4, 0.3, 0).turn((0, 0, 1)).$1, greaterThan(0));
    expect(_camera(4, 0, 0.3).turn((0, 1, 0)).$3, greaterThan(0));
  });

  test('no angle pushes any corner off the board', () {
    for (var id = 1; id <= BlockCatalog.fixedCount; id++) {
      final cells = _cells(id);
      for (var yaw = 0.0; yaw < 2 * pi; yaw += 0.2) {
        for (var pitch = -1.5; pitch <= 1.5; pitch += 0.25) {
          final camera = _camera(id, yaw, pitch);
          for (final (x, y, z) in cells) {
            for (var c = 0; c < 8; c++) {
              final p = camera.project(
                x + (c & 1 == 0 ? -0.5 : 0.5),
                y + (c & 2 == 0 ? -0.5 : 0.5),
                z + (c & 4 == 0 ? -0.5 : 0.5),
              );
              expect(
                p.dx,
                inInclusiveRange(0, _size.width),
                reason: 'level $id',
              );
              expect(
                p.dy,
                inInclusiveRange(0, _size.height),
                reason: 'level $id',
              );
            }
          }
        }
      }
    }
  });

  test('a tap finds the cube drawn on top at that point', () {
    final rng = Random(3);
    for (var i = 0; i < 300; i++) {
      final id = 1 + rng.nextInt(BlockCatalog.fixedCount);
      final camera = _camera(
        id,
        rng.nextDouble() * 2 * pi,
        (rng.nextDouble() * 2 - 1) * BlockCamera.maxPitch,
      );
      final cells = _cells(id).toList();
      final aim = cells[rng.nextInt(cells.length)];
      final at = camera.project(
        aim.$1.toDouble(),
        aim.$2.toDouble(),
        aim.$3.toDouble(),
      );
      final hit = camera.pick(at, cells);
      // Something is there, and it is this cube or one in front of it.
      expect(hit, isNotNull);
      if (hit == aim) continue;
      LatticeCube cube(Cell3 c) =>
          LatticeCube((c.$1.toDouble(), c.$2.toDouble(), c.$3.toDouble()));
      expect(drawsBefore(cube(hit!), cube(aim), camera.eye), isFalse);
    }
    expect(_camera(4, 0, 0).pick(Offset.zero, _cells(4)), isNull);
  });

  group('drawing order', () {
    test('is right for every level from every side', () {
      for (var id = 1; id <= BlockCatalog.fixedCount; id++) {
        final cubes = [
          for (final (x, y, z) in _cells(id))
            LatticeCube((x.toDouble(), y.toDouble(), z.toDouble())),
        ];
        for (var yaw = 0.1; yaw < 2 * pi; yaw += 0.9) {
          for (final pitch in const [-1.4, -0.5, 0.0, 0.5, 1.4]) {
            final eye = _camera(id, yaw, pitch).eye;
            _expectOrdered(backToFront(cubes, eye), eye, 'level $id');
          }
        }
      }
    });

    test('holds while blocks slide, along one axis or several', () {
      final rng = Random(11);
      for (var i = 0; i < 200; i++) {
        final eye = _camera(
          4,
          rng.nextDouble() * 2 * pi,
          (rng.nextDouble() * 2 - 1) * 1.5,
        ).eye;
        final cells = _cells(4);
        final movers = <LatticeCube>[];
        // Two blocks leave, each up its own empty column.
        for (var m = 0; m < 2; m++) {
          final axis = i.isEven ? 1 : m;
          final a = rng.nextInt(3), b = rng.nextInt(3);
          final slide = rng.nextDouble() * 5 - 1;
          final at = switch (axis) {
            0 => (slide, a + 0.0, b + 0.0),
            1 => (a + 0.0, slide, b + 0.0),
            _ => (a + 0.0, b + 0.0, slide),
          };
          cells.removeWhere(
            (c) => switch (axis) {
              0 => c.$2 == a && c.$3 == b,
              1 => c.$1 == a && c.$3 == b,
              _ => c.$1 == a && c.$2 == b,
            },
          );
          movers.add(LatticeCube(at, slidingAxis: axis));
        }
        final cubes = [
          for (final (x, y, z) in cells)
            LatticeCube((x + 0.0, y + 0.0, z + 0.0)),
          ...movers,
        ];
        final out = backToFront(cubes, eye);
        expect(out.toSet(), cubes.toSet());
        // Two movers can cross inside one another here, which real blocks
        // cannot, so only their order against the rest is checked.
        for (final mover in movers) {
          _expectOrdered(
            [
              for (final c in out)
                if (c == mover || c.slidingAxis == null) c,
            ],
            eye,
            'run $i',
          );
        }
      }
    });
  });
}
