# Floor Plan Builder

A modern, production-grade interactive layout engine for Flutter. Build editable floor plans with tables, chairs, walls, doors and custom objects. Supports drag, resize, rotate, JSON serialisation, grid snapping, zoom/pan and a flexible custom-renderer pattern.

---

## Features

- **Rich object model** — Tables (rectangle / round / square), Chairs, Walls, Doors and fully custom objects, all sharing a common `FloorObject` base class.
- **Read-only viewer** — `FloorPlanWidget` with pinch-to-zoom, pan and tap-to-select.
- **Interactive editor** — `FloorPlanEditor` with drag-to-move, resize handle, rotate, long-press context menu (duplicate / delete) and selection highlights.
- **Grid snapping** — configurable `GridSystem` with snap-to-grid support.
- **Relative coordinates** — all positions and sizes use `[0, 1]` fractions so layouts are resolution-independent.
- **JSON round-trip** — full serialisation/deserialisation of the entire layout.
- **Custom renderers** — replace the default painter for any object type or individual object.
- **Backwards compatible** — the legacy `TableModel` / `AppHelper` / `TableWidget` API is still exported.

---

## Installation

```yaml
dependencies:
  floor_plan_builder: ^1.0.0
```

---

## Quick start

### View-only widget

```dart
import 'package:floor_plan_builder/floor_plan_builder.dart';

final layout = FloorLayout(
  name: 'My Restaurant',
  objects: [
    WallObject(id: 'w1', x: 0.0, y: 0.0, width: 1.0, height: 0.02),
    TableObject(
      id: 't1',
      x: 0.1, y: 0.1,
      width: 0.18, height: 0.12,
      label: 'T1',
      seats: 4,
      shape: TableShape.rectangle,
      color: Colors.green,
    ),
  ],
);

FloorPlanWidget(
  layout: layout,
  showGrid: true,
  aspectRatio: 16 / 9,
  onObjectTap: (obj) => print('Tapped: ${obj.label}'),
)
```

### Editable widget

```dart
final controller = EditorController(
  layout: layout,
  grid: const GridSystem(columns: 20, rows: 20, snapEnabled: true),
);

FloorPlanEditor(
  controller: controller,
  showGrid: true,
  aspectRatio: 16 / 9,
  onSelectionChanged: (obj) => print('Selected: $obj'),
)
```

---

## Object types

| Class | `FloorObjectType` | Key extra fields |
|---|---|---|
| `TableObject` | `table` | `shape`, `seats`, `color` |
| `ChairObject` | `chair` | `color` |
| `WallObject` | `wall` | `color`, `thickness` |
| `DoorObject` | `door` | `color`, `showSwing` |
| `CustomObject` | `custom` | `customType`, `color` |

All objects share:

| Field | Type | Description |
|---|---|---|
| `id` | `String` | Unique identifier |
| `x`, `y` | `double` | Top-left corner in relative coords `[0, 1]` |
| `width`, `height` | `double` | Size in relative units `[0, 1]` |
| `rotation` | `double` | Rotation in radians |
| `label` | `String?` | Optional display label |
| `properties` | `Map<String, dynamic>` | Arbitrary metadata |

---

## EditorController API

```dart
// Add / remove
controller.addObject(obj);
controller.removeObject(id);
controller.deleteSelected();

// Selection
controller.select(id);
controller.deselect();

// Transforms
controller.moveObject(id, dx, dy);      // relative delta
controller.resizeObject(id, dw, dh);    // relative delta
controller.rotateObject(id, radians);   // delta radians

// Duplicate
controller.duplicateObject(id);
controller.duplicateSelected();

// JSON
final json = controller.exportJson();
controller.importJson(json);
```

---

## JSON serialisation

```dart
// Serialise
final jsonString = layout.toJsonString();

// Deserialise
final restored = FloorLayout.fromJsonString(jsonString);
```

---

## Custom renderers

Supply a `customBuilders` map to override rendering for a specific object id or
for an entire object type (keyed by `FloorObjectType.name`):

```dart
FloorPlanWidget(
  layout: layout,
  customBuilders: {
    // Override a specific object by id
    'my-bar': (canvas, rect, obj) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        Paint()..color = Colors.brown,
      );
    },
    // Override all chairs
    'chair': (canvas, rect, obj) {
      canvas.drawCircle(rect.center, rect.shortestSide / 2,
          Paint()..color = Colors.blue);
    },
  },
)
```

---

## Grid snapping

```dart
const grid = GridSystem(
  columns: 20,
  rows: 20,
  snapEnabled: true,  // false to disable snapping
);

final controller = EditorController(layout: layout, grid: grid);
```

---

## License

MIT — see [LICENSE](LICENSE).
