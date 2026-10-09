import 'package:floor_plan_builder/core/models/floor_object.dart';
import 'package:flutter/material.dart';

/// A custom user-defined object on the floor plan.
class CustomObject extends FloorObject {
  /// The custom type name (e.g. "plant", "counter").
  final String customType;

  /// Fill colour.
  final Color color;

  const CustomObject({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.height,
    super.rotation,
    super.label,
    super.properties,
    required this.customType,
    this.color = const Color(0xFF9C27B0),
  }) : super(type: FloorObjectType.custom);

  @override
  CustomObject copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    String? label,
    Map<String, dynamic>? properties,
    String? customType,
    Color? color,
  }) {
    return CustomObject(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      label: label ?? this.label,
      properties: properties ?? this.properties,
      customType: customType ?? this.customType,
      color: color ?? this.color,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': 'custom',
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'label': label,
        'customType': customType,
        'color': color.value,
        'properties': properties,
      };

  factory CustomObject.fromJson(Map<String, dynamic> json) {
    return CustomObject(
      id: json['id'] as String,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      rotation: (json['rotation'] as num? ?? 0).toDouble(),
      label: json['label'] as String?,
      customType: json['customType'] as String? ?? 'custom',
      color: json['color'] != null
          ? Color(json['color'] as int)
          : const Color(0xFF9C27B0),
      properties: (json['properties'] as Map<String, dynamic>?) ?? {},
    );
  }
}
