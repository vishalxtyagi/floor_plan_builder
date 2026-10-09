import 'package:flutter/material.dart';

/// Provides grid snapping and alignment helpers.
class GridSystem {
  /// Number of grid columns.
  final int columns;

  /// Number of grid rows.
  final int rows;

  /// Whether snapping is enabled.
  final bool snapEnabled;

  const GridSystem({
    this.columns = 20,
    this.rows = 20,
    this.snapEnabled = true,
  });

  /// Cell width in relative units.
  double get cellWidth => 1.0 / columns;

  /// Cell height in relative units.
  double get cellHeight => 1.0 / rows;

  /// Snaps a relative value to the nearest grid line along X.
  double snapX(double value) {
    if (!snapEnabled) return value;
    return (value / cellWidth).round() * cellWidth;
  }

  /// Snaps a relative value to the nearest grid line along Y.
  double snapY(double value) {
    if (!snapEnabled) return value;
    return (value / cellHeight).round() * cellHeight;
  }

  /// Snaps a relative [Offset] to the nearest grid intersection.
  Offset snapOffset(Offset offset) =>
      Offset(snapX(offset.dx), snapY(offset.dy));

  /// Returns all vertical grid line positions as relative X values.
  List<double> get verticalLines =>
      List.generate(columns + 1, (i) => i * cellWidth);

  /// Returns all horizontal grid line positions as relative Y values.
  List<double> get horizontalLines =>
      List.generate(rows + 1, (i) => i * cellHeight);

  /// Paints the grid onto [canvas] using the given [engine] mapping.
  void paint(
    Canvas canvas,
    Size size, {
    Color color = const Color(0x33000000),
    double strokeWidth = 0.5,
  }) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth;

    for (final x in verticalLines) {
      final screenX = x * size.width;
      canvas.drawLine(
        Offset(screenX, 0),
        Offset(screenX, size.height),
        paint,
      );
    }

    for (final y in horizontalLines) {
      final screenY = y * size.height;
      canvas.drawLine(
        Offset(0, screenY),
        Offset(size.width, screenY),
        paint,
      );
    }
  }
}
