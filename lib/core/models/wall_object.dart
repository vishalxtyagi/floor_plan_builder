import 'package:floor_plan_builder/core/models/floor_object.dart';
import 'package:flutter/material.dart';

/// A wall segment on the floor plan.
class WallObject extends FloorObject {
  /// The wall colour.
  final Color color;

  /// Thickness of the wall in relative units.
  final double thickness;

  const WallObject({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.height,
    super.rotation,
    super.label,
    super.properties,
    this.color = const Color(0xFF607D8B),
    this.thickness = 0.01,
  }) : super(type: FloorObjectType.wall);

  @override
  WallObject copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    String? label,
    Map<String, dynamic>? properties,
    Color? color,
    double? thickness,
  }) {
    return WallObject(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      label: label ?? this.label,
      properties: properties ?? this.properties,
      color: color ?? this.color,
      thickness: thickness ?? this.thickness,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': 'wall',
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'label': label,
        'color': color.value,
        'thickness': thickness,
        'properties': properties,
      };

  factory WallObject.fromJson(Map<String, dynamic> json) {
    return WallObject(
      id: json['id'] as String,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      rotation: (json['rotation'] as num? ?? 0).toDouble(),
      label: json['label'] as String?,
      color: json['color'] != null
          ? Color(json['color'] as int)
          : const Color(0xFF607D8B),
      thickness: (json['thickness'] as num? ?? 0.01).toDouble(),
      properties: (json['properties'] as Map<String, dynamic>?) ?? {},
    );
  }
}
