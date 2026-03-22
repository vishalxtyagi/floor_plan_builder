import 'package:floor_plan_builder/core/models/floor_object.dart';
import 'package:flutter/material.dart';

/// A chair on the floor plan.
class ChairObject extends FloorObject {
  /// Fill colour for the chair.
  final Color color;

  const ChairObject({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.height,
    super.rotation,
    super.label,
    super.properties,
    this.color = const Color(0xFF2196F3),
  }) : super(type: FloorObjectType.chair);

  @override
  ChairObject copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    String? label,
    Map<String, dynamic>? properties,
    Color? color,
  }) {
    return ChairObject(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      label: label ?? this.label,
      properties: properties ?? this.properties,
      color: color ?? this.color,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': 'chair',
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'label': label,
        'color': color.value,
        'properties': properties,
      };

  factory ChairObject.fromJson(Map<String, dynamic> json) {
    return ChairObject(
      id: json['id'] as String,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      rotation: (json['rotation'] as num? ?? 0).toDouble(),
      label: json['label'] as String?,
      color: json['color'] != null
          ? Color(json['color'] as int)
          : const Color(0xFF2196F3),
      properties: (json['properties'] as Map<String, dynamic>?) ?? {},
    );
  }
}
