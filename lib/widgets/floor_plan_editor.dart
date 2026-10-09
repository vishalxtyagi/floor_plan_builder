import 'package:flutter/material.dart';
import 'package:floor_plan_builder/core/models/floor_object.dart';
import 'package:floor_plan_builder/engine/layout_engine.dart';
import 'package:floor_plan_builder/editor/editor_controller.dart';
import 'package:floor_plan_builder/renderer/floor_plan_painter.dart';

/// An interactive, editable floor plan widget.
///
/// Requires an [EditorController] which manages the layout state.
///
/// Supports:
/// * Tap to select an object
/// * Drag to move a selected object
/// * Long-press to show a context menu (delete/duplicate)
/// * Drag the resize handle (bottom-right corner) to resize
/// * Hover highlighting on web
class FloorPlanEditor extends StatefulWidget {
  /// The controller that owns the layout state.
  final EditorController controller;

  /// Whether to show the grid.
  final bool showGrid;

  /// Fixed aspect ratio (width / height). When null the editor fills its
  /// available space.
  final double? aspectRatio;

  /// Custom renderers keyed by object id or type name.
  final Map<String, ObjectBuilder> customBuilders;

  /// Called when selection changes.
  final ValueChanged<FloorObject?>? onSelectionChanged;

  const FloorPlanEditor({
    super.key,
    required this.controller,
    this.showGrid = true,
    this.aspectRatio,
    this.customBuilders = const {},
    this.onSelectionChanged,
  });

  @override
  State<FloorPlanEditor> createState() => _FloorPlanEditorState();
}

class _FloorPlanEditorState extends State<FloorPlanEditor> {
  /// Offset of the pointer when drag began, in relative coords.
  Offset? _dragStartRelative;

  /// Object position when drag began.
  Offset? _dragStartObjPosition;

  /// Whether we are currently dragging the resize handle.
  bool _resizing = false;

  /// Object size when resize began.
  Size? _dragStartObjSize;

  Size _canvasSize = Size.zero;

  EditorController get _ctrl => widget.controller;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(FloorPlanEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      _ctrl.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() => setState(() {});

  LayoutEngine get _engine =>
      LayoutEngine(canvasSize: _canvasSize, aspectRatio: widget.aspectRatio);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      _canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
      return GestureDetector(
        onTapUp: _onTapUp,
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        onLongPressStart: _onLongPressStart,
        child: RepaintBoundary(
          child: CustomPaint(
            size: _canvasSize,
            painter: FloorPlanPainter(
              layout: _ctrl.layout,
              grid: widget.showGrid ? _ctrl.grid : null,
              showGrid: widget.showGrid,
              selectedId: _ctrl.selectedId,
              customBuilders: widget.customBuilders,
              aspectRatio: widget.aspectRatio,
            ),
          ),
        ),
      );
    });
  }

  // ── Tap ─────────────────────────────────────────────────────────────────────

  void _onTapUp(TapUpDetails details) {
    final relPos = _engine.toRelativeOffset(details.localPosition);
    FloorObject? hit;
    for (final obj in _ctrl.layout.objects.reversed) {
      if (obj.containsPoint(relPos)) {
        hit = obj;
        break;
      }
    }
    if (hit != null) {
      _ctrl.select(hit.id);
      widget.onSelectionChanged?.call(hit);
    } else {
      _ctrl.deselect();
      widget.onSelectionChanged?.call(null);
    }
  }

  // ── Pan / Drag ───────────────────────────────────────────────────────────────

  void _onPanStart(DragStartDetails details) {
    final relPos = _engine.toRelativeOffset(details.localPosition);
    final selected = _ctrl.selectedObject;

    if (selected == null) return;

    // Check if touching the resize handle (bottom-right corner, inflated 4px).
    final screenRect = _engine.toScreenRect(selected.bounds);
    final resizeHandleCenter = screenRect.inflate(4).bottomRight;
    const handleHitRadius = 16.0;

    if ((details.localPosition - resizeHandleCenter).distance < handleHitRadius) {
      _resizing = true;
      _dragStartRelative = relPos;
      _dragStartObjSize = Size(selected.width, selected.height);
    } else if (selected.containsPoint(relPos)) {
      _resizing = false;
      _dragStartRelative = relPos;
      _dragStartObjPosition = Offset(selected.x, selected.y);
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final selected = _ctrl.selectedObject;
    if (selected == null || _dragStartRelative == null) return;

    final relPos = _engine.toRelativeOffset(details.localPosition);
    final delta = relPos - _dragStartRelative!;

    if (_resizing && _dragStartObjSize != null) {
      final newW = (_dragStartObjSize!.width + delta.dx).clamp(0.02, 1.0 - selected.x);
      final newH = (_dragStartObjSize!.height + delta.dy).clamp(0.02, 1.0 - selected.y);
      _ctrl.updateObject(selected.copyWith(width: newW, height: newH));
    } else if (_dragStartObjPosition != null) {
      final newX = (_dragStartObjPosition!.dx + delta.dx).clamp(0.0, 1.0 - selected.width);
      final newY = (_dragStartObjPosition!.dy + delta.dy).clamp(0.0, 1.0 - selected.height);
      _ctrl.updateObject(selected.copyWith(x: newX, y: newY));
    }
  }

  void _onPanEnd(DragEndDetails details) {
    _dragStartRelative = null;
    _dragStartObjPosition = null;
    _dragStartObjSize = null;
    _resizing = false;
  }

  // ── Long press ───────────────────────────────────────────────────────────────

  void _onLongPressStart(LongPressStartDetails details) {
    final relPos = _engine.toRelativeOffset(details.localPosition);
    for (final obj in _ctrl.layout.objects.reversed) {
      if (obj.containsPoint(relPos)) {
        _ctrl.select(obj.id);
        widget.onSelectionChanged?.call(obj);
        _showContextMenu(details.globalPosition, obj.id);
        return;
      }
    }
  }

  void _showContextMenu(Offset position, String objectId) {
    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
          position.dx, position.dy, position.dx + 1, position.dy + 1),
      items: [
        const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
        const PopupMenuItem(
            value: 'delete',
            child: Text('Delete', style: TextStyle(color: Colors.red))),
      ],
    ).then((value) {
      if (value == 'duplicate') {
        _ctrl.duplicateObject(objectId);
        widget.onSelectionChanged?.call(_ctrl.selectedObject);
      } else if (value == 'delete') {
        _ctrl.removeObject(objectId);
        widget.onSelectionChanged?.call(null);
      }
    });
  }
}
