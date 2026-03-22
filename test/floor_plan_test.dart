import 'package:flutter_test/flutter_test.dart';
import 'package:floor_plan_builder/core/models/floor_layout.dart';
import 'package:floor_plan_builder/core/models/table_object.dart';
import 'package:floor_plan_builder/core/models/chair_object.dart';
import 'package:floor_plan_builder/core/models/wall_object.dart';
import 'package:floor_plan_builder/core/models/door_object.dart';
import 'package:floor_plan_builder/core/models/custom_object.dart';
import 'package:floor_plan_builder/core/models/floor_object.dart';
import 'package:floor_plan_builder/engine/layout_engine.dart';
import 'package:floor_plan_builder/engine/grid_system.dart';
import 'package:floor_plan_builder/editor/editor_controller.dart';
import 'package:flutter/material.dart';

void main() {
  group('TableObject', () {
    test('constructs with defaults', () {
      final t = TableObject(
        id: '1',
        x: 0.1,
        y: 0.1,
        width: 0.2,
        height: 0.1,
      );
      expect(t.id, '1');
      expect(t.type, FloorObjectType.table);
      expect(t.seats, 4);
      expect(t.shape, TableShape.rectangle);
    });

    test('serialises to / from JSON', () {
      final t = TableObject(
        id: 'abc',
        x: 0.1,
        y: 0.2,
        width: 0.15,
        height: 0.1,
        label: 'T1',
        seats: 6,
        shape: TableShape.round,
        color: const Color(0xFF4CAF50),
      );
      final json = t.toJson();
      final restored = TableObject.fromJson(json);
      expect(restored.id, t.id);
      expect(restored.x, t.x);
      expect(restored.y, t.y);
      expect(restored.width, t.width);
      expect(restored.height, t.height);
      expect(restored.label, t.label);
      expect(restored.seats, t.seats);
      expect(restored.shape, t.shape);
      expect(restored.color.value, t.color.value);
    });

    test('copyWith replaces fields', () {
      final original = TableObject(
        id: '1', x: 0.1, y: 0.1, width: 0.2, height: 0.1);
      final copy = original.copyWith(x: 0.5, label: 'Hello');
      expect(copy.x, 0.5);
      expect(copy.label, 'Hello');
      expect(copy.y, original.y);
    });

    test('bounds and center are correct', () {
      final t = TableObject(
          id: '1', x: 0.1, y: 0.2, width: 0.3, height: 0.4);
      expect(t.bounds, const Rect.fromLTWH(0.1, 0.2, 0.3, 0.4));
      expect(t.center, const Offset(0.25, 0.4));
    });
  });

  group('ChairObject', () {
    test('serialises round-trip', () {
      final c = ChairObject(
        id: 'c1', x: 0.5, y: 0.5, width: 0.05, height: 0.05);
      final restored = ChairObject.fromJson(c.toJson());
      expect(restored.id, c.id);
      expect(restored.type, FloorObjectType.chair);
    });
  });

  group('WallObject', () {
    test('serialises round-trip', () {
      final w = WallObject(
        id: 'w1', x: 0.0, y: 0.0, width: 1.0, height: 0.02);
      final restored = WallObject.fromJson(w.toJson());
      expect(restored.id, w.id);
      expect(restored.thickness, w.thickness);
    });
  });

  group('DoorObject', () {
    test('serialises round-trip', () {
      final d = DoorObject(
        id: 'd1', x: 0.4, y: 0.98, width: 0.1, height: 0.02,
        showSwing: true);
      final restored = DoorObject.fromJson(d.toJson());
      expect(restored.showSwing, true);
    });
  });

  group('CustomObject', () {
    test('serialises round-trip', () {
      final obj = CustomObject(
        id: 'bar', x: 0.1, y: 0.6, width: 0.5, height: 0.08,
        customType: 'counter');
      final restored = CustomObject.fromJson(obj.toJson());
      expect(restored.customType, 'counter');
    });
  });

  group('FloorLayout', () {
    test('adds, updates and removes objects', () {
      var layout = const FloorLayout(name: 'Test');
      final obj = TableObject(
          id: '1', x: 0.1, y: 0.1, width: 0.2, height: 0.1);

      layout = layout.addObject(obj);
      expect(layout.objectCount, 1);

      final updated = obj.copyWith(x: 0.5);
      layout = layout.updateObject('1', updated);
      expect(layout.findById('1')!.x, 0.5);

      layout = layout.removeObject('1');
      expect(layout.objectCount, 0);
    });

    test('serialises to / from JSON string', () {
      final layout = FloorLayout(
        name: 'My Plan',
        objects: [
          TableObject(id: 't1', x: 0.1, y: 0.1, width: 0.2, height: 0.1),
          WallObject(id: 'w1', x: 0.0, y: 0.0, width: 1.0, height: 0.02),
        ],
      );

      final json = layout.toJsonString();
      final restored = FloorLayout.fromJsonString(json);
      expect(restored.name, layout.name);
      expect(restored.objectCount, 2);
      expect(restored.findById('t1'), isNotNull);
      expect(restored.findById('w1'), isNotNull);
    });
  });

  group('LayoutEngine', () {
    const size = Size(800, 600);
    final engine = LayoutEngine(canvasSize: size);

    test('maps (0,0) to top-left', () {
      expect(engine.toScreenOffset(Offset.zero), Offset.zero);
    });

    test('maps (1,1) to bottom-right', () {
      expect(engine.toScreenOffset(const Offset(1, 1)),
          const Offset(800, 600));
    });

    test('round-trips screen -> relative -> screen', () {
      const screen = Offset(200, 150);
      final rel = engine.toRelativeOffset(screen);
      final back = engine.toScreenOffset(rel);
      expect(back.dx, closeTo(screen.dx, 0.001));
      expect(back.dy, closeTo(screen.dy, 0.001));
    });

    test('aspect ratio constrains drawing area', () {
      final e = LayoutEngine(canvasSize: const Size(800, 600), aspectRatio: 1.0);
      expect(e.effectiveSize.width, e.effectiveSize.height);
      expect(e.effectiveSize.width, 600); // constrained by height
    });
  });

  group('GridSystem', () {
    test('snaps to nearest grid cell', () {
      const grid = GridSystem(columns: 10, rows: 10);
      expect(grid.snapX(0.12), closeTo(0.1, 0.001));
      expect(grid.snapX(0.18), closeTo(0.2, 0.001));
    });

    test('returns correct number of lines', () {
      const grid = GridSystem(columns: 5, rows: 5);
      expect(grid.verticalLines.length, 6);
      expect(grid.horizontalLines.length, 6);
    });

    test('no snapping when disabled', () {
      const grid = GridSystem(columns: 10, rows: 10, snapEnabled: false);
      expect(grid.snapX(0.123), 0.123);
    });
  });

  group('EditorController', () {
    late EditorController ctrl;

    setUp(() {
      ctrl = EditorController(
        layout: FloorLayout(
          objects: [
            TableObject(
                id: 't1', x: 0.1, y: 0.1, width: 0.2, height: 0.1),
          ],
        ),
        grid: const GridSystem(snapEnabled: false),
      );
    });

    tearDown(() => ctrl.dispose());

    test('select and deselect', () {
      ctrl.select('t1');
      expect(ctrl.selectedId, 't1');
      ctrl.deselect();
      expect(ctrl.selectedId, isNull);
    });

    test('add object', () {
      ctrl.addObject(ChairObject(
          id: 'c1', x: 0.5, y: 0.5, width: 0.05, height: 0.05));
      expect(ctrl.layout.objectCount, 2);
    });

    test('remove object', () {
      ctrl.removeObject('t1');
      expect(ctrl.layout.objectCount, 0);
      expect(ctrl.selectedId, isNull);
    });

    test('move object clamps to [0,1]', () {
      ctrl.moveObject('t1', -999, -999); // should clamp to 0,0
      final moved = ctrl.layout.findById('t1')!;
      expect(moved.x, 0.0);
      expect(moved.y, 0.0);
    });

    test('duplicate object', () {
      ctrl.select('t1');
      ctrl.duplicateSelected();
      expect(ctrl.layout.objectCount, 2);
      expect(ctrl.selectedId, isNot('t1'));
    });

    test('export and import JSON', () {
      final json = ctrl.exportJson();
      ctrl.importJson(json);
      expect(ctrl.layout.objectCount, 1);
    });

    test('rotate object', () {
      ctrl.rotateObject('t1', 1.5);
      final obj = ctrl.layout.findById('t1')!;
      expect(obj.rotation, closeTo(1.5, 0.001));
    });
  });
}
