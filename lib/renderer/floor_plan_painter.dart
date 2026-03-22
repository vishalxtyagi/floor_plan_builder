import 'dart:math';
import 'package:flutter/material.dart';
import 'package:floor_plan_builder/core/models/floor_object.dart';
import 'package:floor_plan_builder/core/models/floor_layout.dart';
import 'package:floor_plan_builder/core/models/table_object.dart';
import 'package:floor_plan_builder/core/models/chair_object.dart';
import 'package:floor_plan_builder/core/models/wall_object.dart';
import 'package:floor_plan_builder/core/models/door_object.dart';
import 'package:floor_plan_builder/core/models/custom_object.dart';
import 'package:floor_plan_builder/engine/layout_engine.dart';
import 'package:floor_plan_builder/engine/grid_system.dart';

/// Signature for a custom object renderer.
typedef ObjectBuilder = void Function(
    Canvas canvas, Rect screenRect, FloorObject object);

/// [CustomPainter] that renders the entire floor plan layout.
class FloorPlanPainter extends CustomPainter {
  final FloorLayout layout;
  final GridSystem? grid;
  final bool showGrid;
  final String? selectedId;
  final Map<String, ObjectBuilder> customBuilders;
  final double? aspectRatio;

  const FloorPlanPainter({
    required this.layout,
    this.grid,
    this.showGrid = false,
    this.selectedId,
    this.customBuilders = const {},
    this.aspectRatio,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final engine = LayoutEngine(canvasSize: size, aspectRatio: aspectRatio);

    // Draw background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFFF5F5F5),
    );

    // Draw grid
    if (showGrid && grid != null) {
      final eo = engine.effectiveOffset;
      final es = engine.effectiveSize;
      canvas.save();
      canvas.translate(eo.dx, eo.dy);
      grid!.paint(canvas, es);
      canvas.restore();
    }

    // Draw objects (walls first, then doors, then others)
    final ordered = [
      ...layout.objects.where((o) => o.type == FloorObjectType.wall),
      ...layout.objects.where((o) => o.type == FloorObjectType.door),
      ...layout.objects.where((o) =>
          o.type != FloorObjectType.wall && o.type != FloorObjectType.door),
    ];

    for (final obj in ordered) {
      _drawObject(canvas, obj, engine);
    }

    // Draw selection handles
    if (selectedId != null) {
      final selected = layout.findById(selectedId!);
      if (selected != null) {
        _drawSelectionHandles(canvas, selected, engine);
      }
    }
  }

  void _drawObject(Canvas canvas, FloorObject obj, LayoutEngine engine) {
    final screenRect = engine.toScreenRect(obj.bounds);
    final center = screenRect.center;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(obj.rotation);
    canvas.translate(-center.dx, -center.dy);

    // Custom builder takes priority
    if (customBuilders.containsKey(obj.id)) {
      customBuilders[obj.id]!(canvas, screenRect, obj);
    } else if (customBuilders.containsKey(obj.type.name)) {
      customBuilders[obj.type.name]!(canvas, screenRect, obj);
    } else {
      switch (obj.type) {
        case FloorObjectType.table:
          _drawTable(canvas, screenRect, obj as TableObject);
          break;
        case FloorObjectType.chair:
          _drawChair(canvas, screenRect, obj as ChairObject);
          break;
        case FloorObjectType.wall:
          _drawWall(canvas, screenRect, obj as WallObject);
          break;
        case FloorObjectType.door:
          _drawDoor(canvas, screenRect, obj as DoorObject);
          break;
        case FloorObjectType.custom:
          _drawCustom(canvas, screenRect, obj as CustomObject);
          break;
      }
    }

    // Label
    if (obj.label != null && obj.label!.isNotEmpty) {
      _drawLabel(canvas, screenRect, obj.label!);
    }

    canvas.restore();
  }

  void _drawTable(Canvas canvas, Rect rect, TableObject table) {
    final paint = Paint()..color = table.color;
    final borderPaint = Paint()
      ..color = table.color.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    switch (table.shape) {
      case TableShape.round:
        canvas.drawOval(rect, paint);
        canvas.drawOval(rect, borderPaint);
        break;
      case TableShape.square:
      case TableShape.rectangle:
        final rRect = RRect.fromRectAndRadius(rect, const Radius.circular(4));
        canvas.drawRRect(rRect, paint);
        canvas.drawRRect(rRect, borderPaint);
        break;
    }
  }

  void _drawChair(Canvas canvas, Rect rect, ChairObject chair) {
    final paint = Paint()..color = chair.color;
    final borderPaint = Paint()
      ..color = chair.color.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final rRect = RRect.fromRectAndRadius(rect, const Radius.circular(3));
    canvas.drawRRect(rRect, paint);
    canvas.drawRRect(rRect, borderPaint);
  }

  void _drawWall(Canvas canvas, Rect rect, WallObject wall) {
    final paint = Paint()..color = wall.color;
    canvas.drawRect(rect, paint);
  }

  void _drawDoor(Canvas canvas, Rect rect, DoorObject door) {
    final paint = Paint()
      ..color = door.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRect(rect, paint);

    if (door.showSwing) {
      final arcPaint = Paint()
        ..color = door.color.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      final arcRect = Rect.fromLTWH(
        rect.left,
        rect.top,
        rect.width,
        rect.width, // square arc
      );
      canvas.drawArc(arcRect, 0, -pi / 2, false, arcPaint);
    }
  }

  void _drawCustom(Canvas canvas, Rect rect, CustomObject obj) {
    final paint = Paint()..color = obj.color.withOpacity(0.7);
    final borderPaint = Paint()
      ..color = obj.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(rect, paint);
    canvas.drawRect(rect, borderPaint);
  }

  void _drawLabel(Canvas canvas, Rect rect, String label) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.white,
          fontSize: (rect.shortestSide * 0.25).clamp(8.0, 16.0),
          fontWeight: FontWeight.w600,
          shadows: const [
            Shadow(blurRadius: 2, color: Colors.black54),
          ],
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: rect.width);

    textPainter.paint(
      canvas,
      Offset(
        rect.left + (rect.width - textPainter.width) / 2,
        rect.top + (rect.height - textPainter.height) / 2,
      ),
    );
  }

  void _drawSelectionHandles(
      Canvas canvas, FloorObject obj, LayoutEngine engine) {
    final screenRect = engine.toScreenRect(obj.bounds);
    final center = screenRect.center;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(obj.rotation);
    canvas.translate(-center.dx, -center.dy);

    // Selection border
    final borderPaint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    final inflated = screenRect.inflate(4);
    canvas.drawRect(inflated, borderPaint);

    // Corner handles
    final handlePaint = Paint()..color = Colors.blue;
    const handleSize = 8.0;
    for (final corner in [
      inflated.topLeft,
      inflated.topRight,
      inflated.bottomLeft,
      inflated.bottomRight,
    ]) {
      canvas.drawRect(
        Rect.fromCenter(
            center: corner, width: handleSize, height: handleSize),
        handlePaint,
      );
    }

    // Resize handle (bottom-right)
    final resizePaint = Paint()..color = Colors.orange;
    canvas.drawRect(
      Rect.fromCenter(
          center: inflated.bottomRight, width: handleSize, height: handleSize),
      resizePaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(FloorPlanPainter oldDelegate) {
    return oldDelegate.layout != layout ||
        oldDelegate.selectedId != selectedId ||
        oldDelegate.showGrid != showGrid;
  }
}
