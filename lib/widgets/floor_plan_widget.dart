import 'package:flutter/material.dart';
import 'package:floor_plan_builder/core/models/floor_layout.dart';
import 'package:floor_plan_builder/core/models/floor_object.dart';
import 'package:floor_plan_builder/engine/grid_system.dart';
import 'package:floor_plan_builder/engine/layout_engine.dart';
import 'package:floor_plan_builder/renderer/floor_plan_painter.dart';

/// A read-only, zoomable/pannable floor plan widget.
///
/// For an editable version, use [FloorPlanEditor].
class FloorPlanWidget extends StatefulWidget {
  /// The layout to display.
  final FloorLayout layout;

  /// Whether to show the grid.
  final bool showGrid;

  /// Grid configuration.
  final GridSystem grid;

  /// Fixed aspect ratio for the canvas (width / height). When null the widget
  /// fills its available space.
  final double? aspectRatio;

  /// Called when the user taps an object.
  final ValueChanged<FloorObject>? onObjectTap;

  /// Custom renderers keyed by object id or type name.
  final Map<String, ObjectBuilder> customBuilders;

  /// Minimum zoom scale.
  final double minScale;

  /// Maximum zoom scale.
  final double maxScale;

  const FloorPlanWidget({
    super.key,
    required this.layout,
    this.showGrid = false,
    this.grid = const GridSystem(),
    this.aspectRatio,
    this.onObjectTap,
    this.customBuilders = const {},
    this.minScale = 0.5,
    this.maxScale = 4.0,
  });

  @override
  State<FloorPlanWidget> createState() => _FloorPlanWidgetState();
}

class _FloorPlanWidgetState extends State<FloorPlanWidget> {
  final TransformationController _transformController =
      TransformationController();

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
      return InteractiveViewer(
        transformationController: _transformController,
        minScale: widget.minScale,
        maxScale: widget.maxScale,
        child: GestureDetector(
          onTapUp: widget.onObjectTap == null
              ? null
              : (details) => _handleTap(details, canvasSize),
          child: RepaintBoundary(
            child: CustomPaint(
              size: canvasSize,
              painter: FloorPlanPainter(
                layout: widget.layout,
                grid: widget.showGrid ? widget.grid : null,
                showGrid: widget.showGrid,
                customBuilders: widget.customBuilders,
                aspectRatio: widget.aspectRatio,
              ),
            ),
          ),
        ),
      );
    });
  }

  void _handleTap(TapUpDetails details, Size canvasSize) {
    final engine = LayoutEngine(
      canvasSize: canvasSize,
      aspectRatio: widget.aspectRatio,
    );
    final relPos = engine.toRelativeOffset(details.localPosition);

    for (final obj in widget.layout.objects.reversed) {
      if (obj.containsPoint(relPos)) {
        widget.onObjectTap?.call(obj);
        return;
      }
    }
  }
}
