import 'package:floor_plan_builder/core/models/floor_object.dart';
import 'package:flutter/material.dart';

/// Shape variants for a table object.
enum TableShape { rectangle, round, square }

/// A table on the floor plan.
class TableObject extends FloorObject {
  /// The table shape.
  final TableShape shape;

  /// Number of seats around the table.
  final int seats;

  /// Fill colour for the table.
  final Color color;

  const TableObject({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.height,
    super.rotation,
    super.label,
    super.properties,
    this.shape = TableShape.rectangle,
    this.seats = 4,
    this.color = const Color(0xFF4CAF50),
  }) : super(type: FloorObjectType.table);

  @override
  TableObject copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    String? label,
    Map<String, dynamic>? properties,
    TableShape? shape,
    int? seats,
    Color? color,
  }) {
    return TableObject(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      label: label ?? this.label,
      properties: properties ?? this.properties,
      shape: shape ?? this.shape,
      seats: seats ?? this.seats,
      color: color ?? this.color,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': 'table',
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'label': label,
        'shape': shape.name,
        'seats': seats,
        'color': color.value,
        'properties': properties,
      };

  factory TableObject.fromJson(Map<String, dynamic> json) {
    return TableObject(
      id: json['id'] as String,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      rotation: (json['rotation'] as num? ?? 0).toDouble(),
      label: json['label'] as String?,
      shape: TableShape.values.firstWhere(
        (s) => s.name == json['shape'],
        orElse: () => TableShape.rectangle,
      ),
      seats: json['seats'] as int? ?? 4,
      color: json['color'] != null
          ? Color(json['color'] as int)
          : const Color(0xFF4CAF50),
      properties: (json['properties'] as Map<String, dynamic>?) ?? {},
    );
  }
}
