/// Floor Plan Builder — a modern, interactive layout engine for Flutter.
///
/// ## Quick start
///
/// ```dart
/// // Create a layout with some objects
/// final layout = FloorLayout(
///   name: 'My Restaurant',
///   objects: [
///     TableObject(
///       id: '1',
///       x: 0.1, y: 0.1, width: 0.15, height: 0.1,
///       label: 'T1',
///       seats: 4,
///     ),
///   ],
/// );
///
/// // View-only widget
/// FloorPlanWidget(layout: layout, showGrid: true)
///
/// // Editable widget
/// final controller = EditorController(layout: layout);
/// FloorPlanEditor(controller: controller, showGrid: true)
/// ```
library floor_plan_builder;

// Core models
export 'core/models/floor_object.dart';
export 'core/models/table_object.dart';
export 'core/models/chair_object.dart';
export 'core/models/wall_object.dart';
export 'core/models/door_object.dart';
export 'core/models/custom_object.dart';
export 'core/models/floor_layout.dart';

// Engine
export 'engine/layout_engine.dart';
export 'engine/grid_system.dart';

// Editor
export 'editor/editor_controller.dart';

// Renderer
export 'renderer/floor_plan_painter.dart';

// Widgets
export 'widgets/floor_plan_widget.dart';
export 'widgets/floor_plan_editor.dart';

// Legacy (backwards compatibility)
export 'models/table_model.dart';
export 'utils/helper.dart';
