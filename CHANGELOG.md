## 1.0.0

Complete rewrite with a modern, production-grade interactive layout engine.

### New features

* Rich object model: `TableObject`, `ChairObject`, `WallObject`, `DoorObject`, `CustomObject` — all extending the base `FloorObject` class.
* `FloorLayout` — immutable, serialisable container for all floor plan objects with helpers for add / update / remove.
* `LayoutEngine` — maps between relative [0, 1] coordinates and screen pixels, with optional aspect-ratio constraints.
* `GridSystem` — configurable column/row grid with snap-to-grid support.
* `EditorController` — `ChangeNotifier`-based state manager supporting select, move, resize, rotate, duplicate, delete, import and export JSON.
* `FloorPlanWidget` — read-only, zoomable/pannable widget with tap-to-select and custom object renderers.
* `FloorPlanEditor` — fully interactive editor widget with drag-to-move, resize handle, long-press context menu (duplicate/delete), and selection highlight.
* `FloorPlanPainter` — `CustomPainter` rendering all object types with optional grid, selection handles and pluggable custom builders.
* JSON serialisation/deserialisation for the entire layout and all object types.
* Backwards-compatible legacy API (`TableModel`, `AppHelper`, `TableWidget`) preserved.

## 0.0.1

* Initial release.
