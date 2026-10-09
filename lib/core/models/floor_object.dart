import 'package:flutter/material.dart';

/// The type of a floor plan object.
enum FloorObjectType {
  table,
  chair,
  wall,
  door,
  custom,
}

/// Base class for all objects on a floor plan.
///
/// Positions and sizes use relative coordinates in the range [0, 1],
/// where (0, 0) is the top-left and (1, 1) is the bottom-right of the
/// floor plan canvas.
abstract class FloorObject {
  /// Unique identifier for this object.
  final String id;

  /// The type of this object.
  final FloorObjectType type;

  /// Left position as a fraction of the canvas width [0, 1].
  final double x;

  /// Top position as a fraction of the canvas height [0, 1].
  final double y;

  /// Width as a fraction of the canvas width [0, 1].
  final double width;

  /// Height as a fraction of the canvas height [0, 1].
  final double height;

  /// Rotation in radians.
  final double rotation;

  /// Optional label for the object.
  final String? label;

  /// Arbitrary metadata/properties.
  final Map<String, dynamic> properties;

  const FloorObject({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.rotation = 0.0,
    this.label,
    this.properties = const {},
  });

  /// Creates a copy of this object with the given fields replaced.
  FloorObject copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    String? label,
    Map<String, dynamic>? properties,
  });

  /// Serialises this object to a JSON map.
  Map<String, dynamic> toJson();

  /// Returns the axis-aligned bounding rect in relative coordinates.
  Rect get bounds => Rect.fromLTWH(x, y, width, height);

  /// Returns the centre point in relative coordinates.
  Offset get center => Offset(x + width / 2, y + height / 2);

  /// Returns true if [point] (relative coords) is inside this object's bounds.
  bool containsPoint(Offset point) => bounds.contains(point);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is FloorObject && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
